import BackgroundTasks
import Flutter
import ImageIO
import Network
import StoreKit
import SwiftUI
import Translation
import UIKit
import UniformTypeIdentifiers
import Vision
import onnxruntime_objc

/// Where `decodeRgba` and `toPng` decode and encode, one image at a time.
/// Not `Task.detached`: ImageIO blocks its thread, and the software AV1
/// decoder (AVIF on the simulator and on iPhones without hardware AV1) waits
/// for threads of its own. With as many conversions under way as Swift's pool
/// has threads, none of them ever finished, and a Jitendex import (one
/// conversion per image, a group at a time) hung for good.
private let imageQueue = DispatchQueue(label: "mekuru.image_convert", qos: .userInitiated)

/// Whether the device ran out of room. That is the user's to fix, not a bug:
/// Dart's `isStorageFull` knows it by the code `storage_full`.
private func isStorageFull(_ error: Error) -> Bool {
  (error as? CocoaError)?.code == .fileWriteOutOfSpace || (error as? POSIXError)?.code == .ENOSPC
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // ONNX Runtime's official builds send usage events and a device ID to
    // Microsoft unless this is set before its first environment is created.
    setenv("ORT_DISABLE_TELEMETRY", "1", 1)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerStorageChannel(messenger: engineBridge.applicationRegistrar.messenger())
    registerVisionOcrChannel(messenger: engineBridge.applicationRegistrar.messenger())
    registerSandboxRefundChannel(messenger: engineBridge.applicationRegistrar.messenger())
    registerNetworkChannel(messenger: engineBridge.applicationRegistrar.messenger())
    registerImageConvertChannel(messenger: engineBridge.applicationRegistrar.messenger())
    FilesBridge.shared.register(messenger: engineBridge.applicationRegistrar.messenger())
    BackgroundWorkBridge.shared.register(messenger: engineBridge.applicationRegistrar.messenger())
    TranslationBridge.shared.register(messenger: engineBridge.applicationRegistrar.messenger())
    OpenedFilesBridge.shared.register(with: engineBridge.pluginRegistry)
  }

  /// `decodeRgba`: a page as 8-bit RGBA (`{width, height, rgba}`), decoded on
  /// the CPU with ImageIO like `recognizeLines` does, for manga-ocr's crops
  /// and for showing AVIF, which Flutter cannot decode on iOS.
  /// dart:ui's decoder may need the GPU, which iOS refuses while a scan runs
  /// in the background.
  nonisolated static func decodeRgba(_ data: Data) -> Any? {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
      let space = CGColorSpace(name: CGColorSpace.sRGB)
    else { return nil }
    let width = image.width
    let height = image.height
    var pixels = Data(count: width * height * 4)
    let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
      guard
        let context = CGContext(
          data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
          bytesPerRow: width * 4, space: space,
          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
      else { return false }
      context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
      return true
    }
    guard drawn else { return nil }
    return ["width": width, "height": height, "rgba": FlutterStandardTypedData(bytes: pixels)]
  }

  /// `mekuru/vision_ocr`: the text lines Apple Vision finds and reads on one
  /// manga page, as `{width, height, lines: [{box: [x0, y0, x1, y1], text}]}`
  /// in page pixels from the top-left. Dart groups the lines into blocks
  /// (`vision_block_grouping.dart`). This is the iOS stand-in for the Android
  /// detector; use the Swift `RecognizeTextRequest`, not `VNRecognizeTextRequest`,
  /// which barely sees vertical Japanese (measured with tools/vision_recall.swift).
  private func registerVisionOcrChannel(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/vision_ocr", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        if call.method.hasPrefix("mangaOcr") {
          MangaOcrModel.shared.handle(call, result: result)
          return
        }
        if call.method.hasPrefix("ndl") {
          NdlTextRecognizer.shared.handle(call, result: result)
          return
        }
        if call.method == "decodeRgba",
          let bytes = (call.arguments as? FlutterStandardTypedData)?.data
        {
          imageQueue.async {
            let reply = AppDelegate.decodeRgba(bytes)
            DispatchQueue.main.async { result(reply) }
          }
          return
        }
        guard call.method == "recognizeLines",
          let bytes = (call.arguments as? FlutterStandardTypedData)?.data
        else {
          result(FlutterMethodNotImplemented)
          return
        }
        Task.detached(priority: .userInitiated) {
          let reply: Any
          do {
            guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
            else {
              throw NSError(
                domain: "mekuru.vision_ocr", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "The page image could not be decoded."])
            }
            var request = RecognizeTextRequest()
            request.recognitionLanguages = [Locale.Language(identifier: "ja-JP")]
            request.recognitionLevel = .accurate
            // Vision's default skips text under 1/32 of the image height,
            // which is most lettering on a full manga page.
            request.minimumTextHeightFraction = 0
            var lines: [[String: Any]] = []
            for pass in visionPasses(of: image) {
              let (w, h) = (Double(pass.image.width), Double(pass.image.height))
              lines += try await request.perform(on: pass.image).map { line -> [String: Any] in
                // Normalised, origin bottom-left; dx puts the pass back on the page.
                let r = line.boundingBox.cgRect
                return [
                  "box": [
                    r.minX * w + pass.dx, (1 - r.maxY) * h,
                    r.maxX * w + pass.dx, (1 - r.minY) * h,
                  ],
                  "text": line.topCandidates(1).first?.string ?? "",
                ]
              }
            }
            reply = ["width": image.width, "height": image.height, "lines": lines]
          } catch {
            reply = FlutterError(
              code: "vision_failed", message: error.localizedDescription, details: nil)
          }
          await MainActor.run { result(reply) }
        }
      }
  }

  /// `mekuru/ios_storage`: keeps re-downloadable data (MeCab dictionaries,
  /// KanjiVG) out of iCloud/device backups, which App Review requires.
  private func registerStorageChannel(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/ios_storage", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "excludeFromBackup", let paths = call.arguments as? [String] else {
          result(FlutterMethodNotImplemented)
          return
        }
        do {
          for path in paths {
            var url = URL(fileURLWithPath: path)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try url.setResourceValues(values)
          }
          result(nil)
        } catch {
          result(FlutterError(
            code: isStorageFull(error) ? "storage_full" : "exclude_failed",
            message: error.localizedDescription, details: nil))
        }
      }
  }

  /// `mekuru/network`: `isUnmetered` is true when the current network is
  /// neither expensive (cellular, personal hotspot) nor constrained (Low Data
  /// Mode), so a large download can start without asking about mobile data.
  /// `isConnected` is false only when there is no network at all (airplane
  /// mode): a path that needs a connection set up first (a VPN on demand)
  /// counts as connected, so the app asks or tries as before.
  private func registerNetworkChannel(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/network", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "isUnmetered" || call.method == "isConnected" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let connectedOnly = call.method == "isConnected"
        // The first update describes the current path; stop after it. Main
        // is serial, so nothing more arrives once the monitor is cancelled.
        let monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { path in
          monitor.cancel()
          monitor.pathUpdateHandler = nil
          result(
            connectedOnly
              ? path.status != .unsatisfied
              : path.status == .satisfied && !path.isExpensive && !path.isConstrained)
        }
        monitor.start(queue: .main)
      }
  }

  /// `mekuru/image_convert`: images Flutter cannot decode on iOS (AVIF).
  /// `toPng` re-encodes a dictionary image (Jitendex's graphics) as PNG;
  /// UIImage reads AVIF since iOS 16. `decodeRgba` (see above) decodes a manga
  /// page or cover for display as it is (`decodeWithAvifFallback` in Dart).
  /// Both reply null when they cannot read the image.
  private func registerImageConvertChannel(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/image_convert", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        if call.method == "decodeRgba",
          let bytes = (call.arguments as? FlutterStandardTypedData)?.data
        {
          imageQueue.async {
            let reply = AppDelegate.decodeRgba(bytes)
            DispatchQueue.main.async { result(reply) }
          }
          return
        }
        guard call.method == "toPng",
          let bytes = (call.arguments as? FlutterStandardTypedData)?.data
        else {
          result(FlutterMethodNotImplemented)
          return
        }
        imageQueue.async {
          let png = UIImage(data: bytes)?.pngData()
          DispatchQueue.main.async { result(png.map { FlutterStandardTypedData(bytes: $0) }) }
        }
      }
  }

  /// `mekuru/sandbox_refund`: how a tester refunds the Pro purchase. A sandbox
  /// purchase is in no purchase history, so Apple's refund sheet is the only
  /// way. Both methods take the product id and go through
  /// `sandboxTransaction(for:)`, which answers only for test money: an App
  /// Store customer never sees the button and cannot open the sheet.
  private func registerSandboxRefundChannel(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/sandbox_refund", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard let productId = call.arguments as? String else { return result(FlutterMethodNotImplemented) }
        Task { @MainActor in
          let transaction = await sandboxTransaction(for: productId)
          switch call.method {
          case "canRequest":
            result(transaction != nil)
          case "request":
            guard let transaction,
              let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene }).first(where: { $0.activationState == .foregroundActive })
            else {
              return result(FlutterError(code: "refund_unavailable", message: nil, details: nil))
            }
            do {
              result(try await transaction.beginRefundRequest(in: scene) == .success)
            } catch {
              result(FlutterError(code: "refund_failed", message: error.localizedDescription, details: nil))
            }
          default:
            result(FlutterMethodNotImplemented)
          }
        }
      }
  }
}

/// The purchase of `productId` that is not refunded yet, and only when it was
/// paid with test money (TestFlight, a sandbox Apple Account, Xcode). Every
/// App Store customer is `.production`. A list of the allowed environments,
/// so that one Apple adds later stays hidden.
private func sandboxTransaction(for productId: String) async -> StoreKit.Transaction? {
  guard case .verified(let transaction) = await StoreKit.Transaction.latest(for: productId),
    transaction.revocationDate == nil,
    transaction.environment == .sandbox || transaction.environment == .xcode
  else { return nil }
  return transaction
}

/// A double-page spread is read as two pages. Vision misses text on a full
/// spread that it finds on either half alone, because the lettering is small
/// against the whole width. The halves overlap by 7.5% of the page so a line
/// on the gutter is whole in at least one of them; Dart drops the duplicates
/// (`dedupeVisionLines`). Anything portrait is one pass, unchanged.
/// Manga109-s, 174 spreads: block match 72.0% -> 74.9%, CER 28.3% -> 25.8%.
///
/// File level, not a method: the `recognizeLines` handler is an escaping
/// closure, and this needs nothing from the delegate.
private func visionPasses(of image: CGImage) -> [(image: CGImage, dx: Double)] {
  let (w, h) = (Double(image.width), Double(image.height))
  guard w > h else { return [(image, 0)] }
  let seam = (w / 2).rounded()
  let overlap = (w * 0.075).rounded()
  let halves = [
    CGRect(x: 0, y: 0, width: seam + overlap, height: h),
    CGRect(x: seam - overlap, y: 0, width: w - seam + overlap, height: h),
  ]
  let passes = halves.compactMap { rect in
    image.cropping(to: rect).map { (image: $0, dx: Double(rect.minX)) }
  }
  return passes.count == halves.count ? passes : [(image, 0)]
}

/// The manga-ocr model on ONNX Runtime, as thin as it can be: Dart prepares
/// the pixels, runs the greedy decoding loop and cleans the text
/// (`manga_ocr_algorithms.dart`, shared test vectors with Android); this only
/// runs the two sessions. One encode, then one step per token, all on a
/// serial queue. ponytail: lives here to avoid a plugin for one class; move it
/// into `packages/local_manga_ocr/ios` if the iOS side grows.
final class MangaOcrModel {
  static let shared = MangaOcrModel()

  private let queue = DispatchQueue(label: "mekuru.manga_ocr")
  private var env: ORTEnv?
  private var encoder: ORTSession?
  private var decoder: ORTSession?
  private var hiddenStates: ORTValue?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    queue.async {
      let reply: Any?
      do {
        reply = try self.run(call)
      } catch {
        reply = FlutterError(code: "manga_ocr_failed", message: error.localizedDescription, details: nil)
      }
      DispatchQueue.main.async { result(reply) }
    }
  }

  private func run(_ call: FlutterMethodCall) throws -> Any? {
    switch call.method {
    case "mangaOcrLoad":
      guard let args = call.arguments as? [String: String],
        let encoderPath = args["encoder"], let decoderPath = args["decoder"]
      else { return FlutterMethodNotImplemented }
      if encoder == nil {
        let env = try ORTEnv(loggingLevel: .warning)
        let options = try ORTSessionOptions()
        encoder = try ORTSession(env: env, modelPath: encoderPath, sessionOptions: options)
        decoder = try ORTSession(env: env, modelPath: decoderPath, sessionOptions: options)
        self.env = env
      }
      return true
    case "mangaOcrUnload":
      (encoder, decoder, hiddenStates, env) = (nil, nil, nil, nil)
      return nil
    case "mangaOcrEncode":
      // float32 [1, 3, 224, 224], already normalised.
      guard let pixels = (call.arguments as? FlutterStandardTypedData)?.data, let encoder else {
        return FlutterMethodNotImplemented
      }
      let input = try ORTValue(
        tensorData: NSMutableData(data: pixels), elementType: .float, shape: [1, 3, 224, 224])
      hiddenStates = try encoder.run(
        withInputs: ["pixel_values": input], outputNames: ["last_hidden_state"], runOptions: nil
      )["last_hidden_state"]
      return nil
    case "mangaOcrStep":
      // The token ids so far; answers the logits for the next token.
      guard let ids = call.arguments as? [Int], let decoder, let hiddenStates else {
        return FlutterMethodNotImplemented
      }
      let idData = NSMutableData(length: ids.count * MemoryLayout<Int64>.size)!
      let idPointer = idData.mutableBytes.bindMemory(to: Int64.self, capacity: ids.count)
      for (i, id) in ids.enumerated() { idPointer[i] = Int64(id) }
      let input = try ORTValue(
        tensorData: idData, elementType: .int64, shape: [1, NSNumber(value: ids.count)])
      let logits = try decoder.run(
        withInputs: ["input_ids": input, "encoder_hidden_states": hiddenStates],
        outputNames: ["logits"], runOptions: nil)["logits"]!
      // [1, ids.count, vocabulary]: keep the last position only.
      let all = try logits.tensorData() as Data
      let vocabulary = all.count / MemoryLayout<Float>.size / ids.count
      let last = all.suffix(vocabulary * MemoryLayout<Float>.size)
      return FlutterStandardTypedData(float32: Data(last))
    default:
      return FlutterMethodNotImplemented
    }
  }
}

/// NDLOCR-Lite's text-line recognizer (PARSeq, National Diet Library, CC BY
/// 4.0) on ONNX Runtime, as thin as `MangaOcrModel`: Dart crops, resizes and
/// normalises the line and decodes the logits (`ndl_ocr_algorithms.dart`);
/// this only runs the one session, on its own serial queue.
///  - `ndlLoad(path)`: loads the .onnx, again only when the path changed.
///  - `ndlRun(float32 [1, 3, 24, 768])`: `{logits: float32, steps, classes}`,
///    the output `[1, steps, classes]` as it is.
///  - `ndlUnload()`.
final class NdlTextRecognizer {
  static let shared = NdlTextRecognizer()

  private let queue = DispatchQueue(label: "mekuru.ndl_text")
  private var env: ORTEnv?
  private var session: ORTSession?
  private var modelPath: String?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    queue.async {
      let reply: Any?
      do {
        reply = try self.run(call)
      } catch {
        reply = FlutterError(code: "ndl_failed", message: error.localizedDescription, details: nil)
      }
      DispatchQueue.main.async { result(reply) }
    }
  }

  private func run(_ call: FlutterMethodCall) throws -> Any? {
    switch call.method {
    case "ndlLoad":
      guard let path = call.arguments as? String else { return FlutterMethodNotImplemented }
      if session == nil || path != modelPath {
        (session, modelPath, env) = (nil, nil, nil)
        let env = try ORTEnv(loggingLevel: .warning)
        let options = try ORTSessionOptions()
        session = try ORTSession(env: env, modelPath: path, sessionOptions: options)
        self.env = env
        modelPath = path
      }
      return true
    case "ndlUnload":
      (session, modelPath, env) = (nil, nil, nil)
      return nil
    case "ndlRun":
      guard let pixels = (call.arguments as? FlutterStandardTypedData)?.data, let session else {
        return FlutterMethodNotImplemented
      }
      // The export names its tensors "images" and "40489": ask, rather than
      // hard-code a number the next export changes.
      guard let inputName = try session.inputNames().first,
        let outputName = try session.outputNames().first
      else { return FlutterMethodNotImplemented }
      let input = try ORTValue(
        tensorData: NSMutableData(data: pixels), elementType: .float, shape: [1, 3, 24, 768])
      guard
        let logits = try session.run(
          withInputs: [inputName: input], outputNames: [outputName], runOptions: nil)[outputName]
      else { return FlutterMethodNotImplemented }
      let shape = try logits.tensorTypeAndShapeInfo().shape
      guard shape.count == 3 else { return FlutterMethodNotImplemented }
      // tensorData() shares the output's memory, which goes with `logits`:
      // copy it before the reply leaves this scope.
      let raw = try logits.tensorData()
      return [
        "logits": FlutterStandardTypedData(float32: Data(bytes: raw.bytes, count: raw.length)),
        "steps": shape[1].intValue,
        "classes": shape[2].intValue,
      ]
    default:
      return FlutterMethodNotImplemented
    }
  }
}

/// `mekuru/ios_files`: document-picker calls the plugins in the app can't make
/// safely: full backup's multi-gigabyte files, and folder picks.
///  - `exportFile(path)`: lets the user choose where the file goes and MOVES
///    it there (no second copy on disk). True when moved, false if cancelled.
///  - `pickZip()`: a local copy of the zip the user picked, or nil. The caller
///    deletes the copy when done.
///  - `pickFolder()`: the path of the folder the user picked, or nil. Used by
///    the mokuro folder import.
///  - `freeBytes()`: space the system is willing to give the app.
///  - `download(paths)`: has the system download those files in a picked
///    folder that are still only in iCloud, and answers when it is done.
///    Fails with `not_downloaded` when the system reports an error.
final class FilesBridge: NSObject, UIDocumentPickerDelegate {
  static let shared = FilesBridge()
  private var pending: FlutterResult?
  private var exporting = false
  /// The last folder `pickFolder` returned, while its security scope is open.
  private var openFolder: URL?

  func register(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/ios_files", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        guard let self else { return }
        switch call.method {
        case "exportFile":
          guard let path = call.arguments as? String else { return result(FlutterMethodNotImplemented) }
          self.present(
            UIDocumentPickerViewController(forExporting: [URL(fileURLWithPath: path)], asCopy: false),
            exporting: true, result: result)
        case "pickZip":
          self.present(
            UIDocumentPickerViewController(forOpeningContentTypes: [.zip], asCopy: true),
            exporting: false, result: result)
        case "pickFolder":
          self.present(
            UIDocumentPickerViewController(forOpeningContentTypes: [.folder], asCopy: false),
            exporting: false, result: result)
        case "freeBytes":
          let values = try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
          result(values?.volumeAvailableCapacityForImportantUsage)
        case "download":
          guard let paths = call.arguments as? [String] else { return result(FlutterMethodNotImplemented) }
          Self.download(paths, result: result)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }

  /// A coordinated read is what makes the system fetch a file for an app, and
  /// it waits for the file. Starting every download first lets them run side
  /// by side instead of one per read.
  private static func download(_ paths: [String], result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let urls = paths.map { URL(filePath: $0, directoryHint: .notDirectory) }
      for url in urls {
        try? FileManager.default.startDownloadingUbiquitousItem(at: url)
      }
      let coordinator = NSFileCoordinator()
      coordinator.coordinate(
        with: urls.map { NSFileAccessIntent.readingIntent(with: $0) }, queue: OperationQueue()
      ) { error in
        withExtendedLifetime(coordinator) {}
        let answer = error.map { error -> FlutterError in
          let nsError = error as NSError
          return FlutterError(
            code: "not_downloaded", message: "\(nsError.domain) \(nsError.code)", details: nil)
        }
        DispatchQueue.main.async { result(answer) }
      }
    }
  }

  private func present(_ picker: UIDocumentPickerViewController, exporting: Bool, result: @escaping FlutterResult) {
    guard pending == nil, let top = topViewController() else {
      return result(FlutterError(code: "picker_unavailable", message: nil, details: nil))
    }
    pending = result
    self.exporting = exporting
    picker.delegate = self
    top.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    // A picked folder is outside the sandbox: reading it needs its security
    // scope open. It stays open until the next folder pick, because the import
    // reads the folder after this call returns.
    if let url = urls.first, url.hasDirectoryPath {
      openFolder?.stopAccessingSecurityScopedResource()
      openFolder = url.startAccessingSecurityScopedResource() ? url : nil
    }
    pending?(exporting ? true : urls.first?.path)
    pending = nil
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    pending?(exporting ? false : nil)
    pending = nil
  }
}

/// `mekuru/opened_files`: the files other apps opened in Mekuru (a tap in
/// Files, Share, "Open in"). The same calls as on Android:
///  - `take()`: those that arrived since the last call, as `{uri, name}`.
///  - `copy({uri, path})`: copies one to `path`. Fails with `storage_full`,
///    or with `unreadable`.
/// Calls Dart's `opened` when files arrive.
final class OpenedFilesBridge: NSObject, FlutterSceneLifeCycleDelegate {
  static let shared = OpenedFilesBridge()

  private struct OpenedFile {
    /// The URL as it came: one made again from its text has no right to read
    /// a file outside the app.
    let url: URL
    let isScoped: Bool
    /// The system made this copy for Mekuru, and nothing else deletes it.
    let isCopy: Bool
  }

  private var channel: FlutterMethodChannel?
  /// Not taken by Dart yet.
  private var pending: [OpenedFile] = []
  /// Taken, not copied yet, by the text of their URL.
  private var taken: [String: OpenedFile] = [:]

  func register(with registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "OpenedFilesBridge") else { return }
    registrar.addSceneDelegate(self)
    let channel = FlutterMethodChannel(
      name: "mekuru/opened_files", binaryMessenger: registrar.messenger())
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      switch call.method {
      case "take":
        let files = self.pending
        self.pending = []
        for file in files { self.taken[file.url.absoluteString] = file }
        result(files.map { ["uri": $0.url.absoluteString, "name": $0.url.lastPathComponent] })
      case "copy":
        guard let args = call.arguments as? [String: String], let uri = args["uri"],
          let path = args["path"]
        else { return result(FlutterMethodNotImplemented) }
        guard let file = self.taken.removeValue(forKey: uri) else {
          return result(FlutterError(code: "unreadable", message: "not taken", details: nil))
        }
        Self.copy(file, to: path, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    receive(connectionOptions?.urlContexts ?? [])
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    receive(URLContexts)
  }

  /// True when there were files among them: any other URL is for a plugin.
  private func receive(_ contexts: Set<UIOpenURLContext>) -> Bool {
    let files = contexts.filter { $0.url.isFileURL }
    guard !files.isEmpty else { return false }
    pending += files.map {
      OpenedFile(
        url: $0.url, isScoped: $0.url.startAccessingSecurityScopedResource(),
        isCopy: !$0.options.openInPlace)
    }
    channel?.invokeMethod("opened", arguments: nil)
    return true
  }

  private static func copy(_ file: OpenedFile, to path: String, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      var failure: Error?
      var refusal: NSError?
      // A coordinated read waits for a file that is still only in iCloud.
      NSFileCoordinator().coordinate(readingItemAt: file.url, options: [], error: &refusal) { source in
        do {
          try FileManager.default.copyItem(at: source, to: URL(fileURLWithPath: path))
        } catch {
          failure = error
        }
      }
      if file.isScoped { file.url.stopAccessingSecurityScopedResource() }
      if file.isCopy { try? FileManager.default.removeItem(at: file.url) }
      let answer = (failure ?? refusal).map { error -> FlutterError in
        let nsError = error as NSError
        // Its code, not its text, which names the file.
        return FlutterError(
          code: isStorageFull(error) ? "storage_full" : "unreadable",
          message: "\(nsError.domain) \(nsError.code)", details: nil)
      }
      DispatchQueue.main.async { result(answer) }
    }
  }
}

/// `mekuru/background_work`: keeps Mekuru running after the user leaves it
/// while work they started is in progress (server book downloads, OCR scans),
/// as one iOS 26 `BGContinuedProcessingTask` at a time. The system shows its
/// title, subtitle and progress in a Live Activity the user can cancel.
///  - `begin({title, subtitle})`: submit a task; false if the system refused.
///  - `update({completed, total, title, subtitle})`: report progress. The
///    system ends tasks that report none first.
///  - `end(success)`: complete the task.
/// Calls Dart's `expired` when the system or the user ends the task early;
/// the work must then stop. Swiping the app away ends it without a call.
final class BackgroundWorkBridge {
  static let shared = BackgroundWorkBridge()
  private var channel: FlutterMethodChannel?
  /// Identifier of the submitted task, until it ends.
  private var identifier: String?
  private var task: BGContinuedProcessingTask?
  private var latest: (completed: Int64, total: Int64, title: String, subtitle: String)?

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "mekuru/background_work", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "begin":
        result(
          self.begin(
            title: args["title"] as? String ?? "",
            subtitle: args["subtitle"] as? String ?? ""))
      case "update":
        self.latest = (
          completed: (args["completed"] as? NSNumber)?.int64Value ?? 0,
          total: max((args["total"] as? NSNumber)?.int64Value ?? 1, 1),
          title: args["title"] as? String ?? "",
          subtitle: args["subtitle"] as? String ?? ""
        )
        self.apply()
        result(nil)
      case "end":
        self.end(success: call.arguments as? Bool ?? true)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func begin(title: String, subtitle: String) -> Bool {
    if identifier != nil { return true }
    // Unique per task: one identifier can't get a second launch handler. The
    // prefix is allowed by BGTaskSchedulerPermittedIdentifiers in Info.plist.
    let bundle = Bundle.main.bundleIdentifier ?? "moe.matthew.mekuru"
    let id = "\(bundle).work.\(UUID().uuidString)"
    let registered = BGTaskScheduler.shared.register(forTaskWithIdentifier: id, using: .main) {
      [weak self] task in
      guard let task = task as? BGContinuedProcessingTask else { return }
      self?.launched(task, id: id)
    }
    guard registered else { return false }
    let request = BGContinuedProcessingTaskRequest(identifier: id, title: title, subtitle: subtitle)
    // Start now or not at all (Apple's advice for this task type): the work
    // itself has already started and carries on in the foreground anyway.
    request.strategy = .fail
    do {
      try BGTaskScheduler.shared.submit(request)
    } catch {
      NSLog("[BackgroundWork] submit failed: \(error)")
      return false
    }
    identifier = id
    latest = (completed: 0, total: 1, title: title, subtitle: subtitle)
    return true
  }

  private func launched(_ task: BGContinuedProcessingTask, id: String) {
    // The work ended before the system started the task.
    guard id == identifier else {
      task.setTaskCompleted(success: true)
      return
    }
    NSLog("[BackgroundWork] task started")
    self.task = task
    task.expirationHandler = { [weak self] in
      DispatchQueue.main.async { self?.expired(task) }
    }
    apply()
  }

  private func apply() {
    guard let task, let latest else { return }
    task.progress.totalUnitCount = latest.total
    task.progress.completedUnitCount = min(latest.completed, latest.total)
    if task.title != latest.title || task.subtitle != latest.subtitle {
      task.updateTitle(latest.title, subtitle: latest.subtitle)
    }
  }

  private func expired(_ task: BGContinuedProcessingTask) {
    guard task === self.task else { return }
    NSLog("[BackgroundWork] task expired")
    self.task = nil
    identifier = nil
    latest = nil
    task.setTaskCompleted(success: false)
    channel?.invokeMethod("expired", arguments: nil)
  }

  private func end(success: Bool) {
    task?.setTaskCompleted(success: success)
    task = nil
    identifier = nil
    latest = nil
  }
}

/// The view controller on top of the key window, for presenting or hosting
/// UI from a channel call.
func topViewController() -> UIViewController? {
  var top = UIApplication.shared.connectedScenes
    .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first?.rootViewController
  while let presented = top?.presentedViewController { top = presented }
  return top
}

/// `mekuru/translation`: Apple's on-device Translation framework for the
/// lookup sheet's Sentence tab. Japanese is always the source; `target` is a
/// BCP 47 tag (`en`, `es`, `id`, `zh-Hans`).
///  - `status({target})`: `installed`, `needsDownload` or `unsupported`.
///  - `translate({text, target})`: the translation; needs `installed`.
///  - `download({target})`: Apple's own prompt to download the language
///    pack. Replies once the user has answered; Dart asks `status` again.
/// The Simulator cannot translate (Apple), so it reports `unsupported`.
@MainActor
final class TranslationBridge {
  static let shared = TranslationBridge()
  private let japanese = Locale.Language(identifier: "ja")
  private var session: (target: String, session: TranslationSession)?
  /// The invisible SwiftUI view whose translation task asks for a download.
  private var host: UIViewController?
  private var pendingDownload: CheckedContinuation<Void, Never>?

  func register(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mekuru/translation", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        let args = call.arguments as? [String: Any] ?? [:]
        guard let tag = args["target"] as? String else { return result(FlutterMethodNotImplemented) }
        Task { @MainActor in
          let bridge = TranslationBridge.shared
          switch call.method {
          case "status":
            result(await bridge.status(tag))
          case "translate":
            do {
              result(try await bridge.translate(args["text"] as? String ?? "", to: tag))
            } catch {
              result(FlutterError(code: "translation_failed", message: error.localizedDescription, details: nil))
            }
          case "download":
            await bridge.download(tag)
            result(nil)
          default:
            result(FlutterMethodNotImplemented)
          }
        }
      }
  }

  private func status(_ tag: String) async -> String {
    #if targetEnvironment(simulator)
      return "unsupported"
    #else
      switch await LanguageAvailability().status(from: japanese, to: Locale.Language(identifier: tag)) {
      case .installed: return "installed"
      case .supported: return "needsDownload"
      default: return "unsupported"
      }
    #endif
  }

  private func translate(_ text: String, to tag: String) async throws -> String {
    let session = sessionFor(tag)
    do {
      return try await session.translate(text).targetText
    } catch {
      // The pack may have been removed in Settings: start afresh next time.
      self.session = nil
      throw error
    }
  }

  private func sessionFor(_ tag: String) -> TranslationSession {
    if let session, session.target == tag { return session.session }
    let target = Locale.Language(identifier: tag)
    let created: TranslationSession
    if #available(iOS 26.4, *) {
      // Apple Intelligence where the device has it, the usual model elsewhere.
      created = TranslationSession(installedSource: japanese, target: target, preferredStrategy: .highFidelity)
    } else {
      created = TranslationSession(installedSource: japanese, target: target)
    }
    session = (tag, created)
    return created
  }

  /// A session made in code cannot download languages; only one handed to a
  /// SwiftUI `translationTask` can, so a 1-point clear view hosts that task.
  private func download(_ tag: String) async {
    guard pendingDownload == nil, let top = topViewController() else { return }
    let view = Color.clear.translationTask(source: japanese, target: Locale.Language(identifier: tag)) { session in
      // Declining Apple's sheet throws; Dart checks the status either way.
      try? await session.prepareTranslation()
      await TranslationBridge.shared.finishDownload()
    }
    let host = UIHostingController(rootView: view)
    host.view.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
    host.view.backgroundColor = .clear
    host.view.isUserInteractionEnabled = false
    top.addChild(host)
    top.view.addSubview(host.view)
    host.didMove(toParent: top)
    self.host = host
    await withCheckedContinuation { pendingDownload = $0 }
  }

  /// Runs after `prepareTranslation()` has returned: Apple forbids using the
  /// task's session once its view is gone.
  private func finishDownload() {
    if let host {
      host.willMove(toParent: nil)
      host.view.removeFromSuperview()
      host.removeFromParent()
    }
    host = nil
    session = nil
    pendingDownload?.resume()
    pendingDownload = nil
  }
}
