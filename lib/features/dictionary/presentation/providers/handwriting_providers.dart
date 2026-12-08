import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/platform/network_status.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/kanji_recognizer.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/ml_kit_handwriting.dart';
import 'package:mekuru/shared/downloads/download_tile_state.dart';

/// The one ML Kit recognizer, which keeps its loaded model between pads.
final _mlKitProvider = Provider<MlKitHandwriting>((ref) => MlKitHandwriting());

final kanjiRecognizerProvider = Provider<KanjiRecognizer>(
  (ref) => ref.watch(_mlKitProvider),
);

final handwritingModelProvider = Provider<HandwritingModel>(
  (ref) => ref.watch(_mlKitProvider),
);

/// Whether the recognition model is on the device, and its download and
/// delete, for the draw pad and the Downloads screen.
class HandwritingModelNotifier extends DownloadTileNotifier {
  HandwritingModel get _model => ref.read(handwritingModelProvider);

  @override
  Future<void> checkStatus() => checking(
    'Handwriting',
    () async => (installed: await _model.isInstalled(), fileCount: 0),
  );

  /// ML Kit reports no progress, so the tile shows a spinner. Its Wi-Fi-only
  /// switch works on Android only: on iOS a download that loses Wi-Fi goes on
  /// over mobile data.
  @override
  Future<void> download(NetworkConsent network) => downloading((_) async {
    await _model.download(wifiOnly: network == NetworkConsent.wifiOnly);
    return 0;
  });

  @override
  Future<void> delete() => deleting(_model.delete);
}

final handwritingModelStateProvider =
    NotifierProvider<HandwritingModelNotifier, DownloadTileState>(
      HandwritingModelNotifier.new,
    );
