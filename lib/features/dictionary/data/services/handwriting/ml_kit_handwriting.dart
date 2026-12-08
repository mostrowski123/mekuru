import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart'
    as mlkit;
import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/handwriting_recognizer.dart';

/// Google ML Kit Digital Ink's Japanese model, which runs on the device once
/// downloaded. ML Kit's own model manager downloads it from Google, so it
/// cannot go through `runDownload` or carry a SHA-256 pin.
class MlKitHandwriting implements HandwritingRecognizer {
  static const _language = 'ja';

  final _manager = mlkit.DigitalInkRecognizerModelManager();
  mlkit.DigitalInkRecognizer? _recognizer;

  @override
  Future<bool> isInstalled() => _manager.isModelDownloaded(_language);

  @override
  Future<void> download({required bool wifiOnly}) async {
    if (!await _manager.downloadModel(_language, isWifiRequired: wifiOnly)) {
      throw const HandwritingModelDownloadFailed();
    }
  }

  @override
  Future<void> delete() async {
    await _recognizer?.close();
    _recognizer = null;
    await _manager.deleteModel(_language);
  }

  @override
  Future<List<String>> recognize(
    List<InkStroke> strokes, {
    required double width,
    required double height,
  }) async {
    final ink = mlkit.Ink()
      ..strokes = [
        for (final stroke in strokes)
          mlkit.Stroke()
            ..points = [
              for (final p in stroke) mlkit.StrokePoint(x: p.x, y: p.y, t: p.t),
            ],
      ];
    final recognizer = _recognizer ??= mlkit.DigitalInkRecognizer(
      languageCode: _language,
    );
    final candidates = await recognizer.recognize(
      ink,
      context: mlkit.DigitalInkRecognitionContext(
        preContext: '',
        writingArea: mlkit.WritingArea(width: width, height: height),
      ),
    );
    // ML Kit also offers kana and words: the pad offers single kanji, each
    // once, in ML Kit's order.
    return [
      ...{
        for (final c in candidates)
          if (isSingleKanji(c.text)) c.text,
      },
    ];
  }
}

/// ML Kit reported that the model did not download.
class HandwritingModelDownloadFailed implements Exception {
  const HandwritingModelDownloadFailed();
}
