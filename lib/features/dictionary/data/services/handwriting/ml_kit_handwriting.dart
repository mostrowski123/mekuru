import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart'
    as mlkit;
import 'package:mekuru/features/dictionary/data/services/handwriting/kanji_recognizer.dart';

/// The Japanese model's size, as ML Kit documents its models ("around 20MB").
const handwritingModelSize = '20 MB';

/// Google ML Kit Digital Ink's Japanese model, which runs on the device once
/// downloaded. ML Kit's own model manager downloads it from Google, so it
/// cannot go through `runDownload` or carry a SHA-256 pin.
class MlKitHandwriting implements KanjiRecognizer, HandwritingModel {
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
    return singleKanji(candidates.map((c) => c.text));
  }
}

/// ML Kit reported that the model did not download.
class HandwritingModelDownloadFailed implements Exception {
  const HandwritingModelDownloadFailed();
}
