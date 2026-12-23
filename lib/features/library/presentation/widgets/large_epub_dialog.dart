import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/platform/device_memory.dart';
import 'package:mekuru/features/library/data/services/epub_parser.dart';
import 'package:mekuru/l10n/l10n.dart';

/// True to proceed with the import. Warns once when one of the EPUBs at
/// [filePaths] exceeds [largeEpubWarnBytes] on a device whose RAM makes the
/// reader's whole-file JS-heap load likely to fail.
Future<bool> confirmLargeEpubImport(
  BuildContext context,
  List<String> filePaths,
) async {
  var largestBytes = 0;
  for (final path in filePaths) {
    try {
      final len = await File(path).length();
      if (len > largestBytes) largestBytes = len;
    } catch (_) {
      // Unreadable file: let the import flow surface the real error.
    }
  }
  if (largestBytes <= largeEpubWarnBytes || !await _isLowMemoryDevice()) {
    return true;
  }

  if (!context.mounted) return false;
  final proceed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.l10n.libraryLargeImportWarnTitle),
      content: Text(
        context.l10n.libraryLargeImportWarnBody(
          sizeMb: largestBytes ~/ (1024 * 1024),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(context.l10n.libraryLargeImportWarnAction),
        ),
      ],
    ),
  );
  return proceed == true;
}

Future<bool> _isLowMemoryDevice() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) {
    return deviceLowOnMemory(minTotalMb: lowRamDeviceThresholdMb, minFreeMb: 0);
  }
  try {
    final info = await DeviceInfoPlugin().iosInfo;
    return info.physicalRamSize < lowRamDeviceThresholdMb;
  } catch (_) {
    return false; // no device info → don't nag
  }
}
