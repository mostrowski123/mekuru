import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/secret_store.dart';
import 'package:mekuru/features/manga/presentation/screens/pro_upgrade_screen.dart';
import 'package:mekuru/features/settings/data/services/ocr_server_config.dart'
    as ocr_server_config;
import 'package:mekuru/features/settings/presentation/screens/reading_settings_screen.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/app_routes.dart';

import '../../data/services/ocr_billing_client.dart';

class OcrPurchaseFlow {
  OcrPurchaseFlow({
    SecretStore? ocrAuthSecretStorage,
    OcrBillingClient? billingClient,
    Future<bool> Function()? readProUnlocked,
    Future<String?> Function()? loadCustomServerBearerKey,
    Future<void> Function(BuildContext context)? openProUpgradeScreen,
    Future<void> Function(BuildContext context)? openSettingsScreen,
  }) : _ocrAuthSecretStorage =
           ocrAuthSecretStorage ?? ocr_server_config.ocrCustomServerSecretStore,
       _billingClient = billingClient ?? OcrBillingClient(),
       _readProUnlockedOverride = readProUnlocked,
       _loadCustomServerBearerKeyOverride = loadCustomServerBearerKey,
       _openProUpgradeScreenOverride = openProUpgradeScreen,
       _openSettingsScreenOverride = openSettingsScreen;

  /// Replaceable so tests and integration apps can inject a Pro state without
  /// overriding `proUnlockedProvider` a second time.
  static OcrPurchaseFlow instance = OcrPurchaseFlow();

  final SecretStore _ocrAuthSecretStorage;
  final OcrBillingClient _billingClient;
  final Future<bool> Function()? _readProUnlockedOverride;
  final Future<String?> Function()? _loadCustomServerBearerKeyOverride;
  final Future<void> Function(BuildContext context)?
  _openProUpgradeScreenOverride;
  final Future<void> Function(BuildContext context)?
  _openSettingsScreenOverride;

  Future<bool> ensureProAndCustomOcrReady(
    BuildContext context, {
    required String Function() getServerUrl,
  }) async {
    while (true) {
      if (!context.mounted) return false;
      if (!await ensurePro(context)) return false;
      if (!context.mounted) return false;

      final serverUrl = getServerUrl().trim();
      if (ocr_server_config.isUnsetOrBuiltInOcrServerUrl(serverUrl)) {
        final action = await _showCustomServerRequiredDialog(context);
        if (action != _ServerSetupDialogAction.openSettings) {
          return false;
        }
        if (!context.mounted) return false;
        await _openSettingsScreen(context);
        continue;
      }

      final customBearerKey = await _loadCustomServerBearerKey();
      if (customBearerKey == null || customBearerKey.trim().isEmpty) {
        if (!context.mounted) return false;
        final action = await _showCustomServerKeyRequiredDialog(context);
        if (action != _CustomServerDialogAction.openSettings) {
          return false;
        }
        if (!context.mounted) return false;
        await _openSettingsScreen(context);
        continue;
      }

      return true;
    }
  }

  /// True when Pro is unlocked, opening the Pro screen (attributed to [source])
  /// once when it is not.
  Future<bool> ensurePro(
    BuildContext context, {
    String source = 'ocr_setup',
  }) async {
    if (await _readProUnlocked()) return true;
    if (!context.mounted) return false;
    await _openProUpgradeScreen(context, source);
    return context.mounted && await _readProUnlocked();
  }

  Future<bool> _readProUnlocked() async {
    if (_readProUnlockedOverride != null) {
      return _readProUnlockedOverride();
    }

    final localStatus = await _billingClient.readLastKnownStatus();
    if (localStatus?.ocrUnlocked ?? false) {
      return true;
    }

    final refreshedStatus = await _billingClient.refreshStatusIfAuthenticated(
      forceRefresh: localStatus == null,
    );
    return refreshedStatus?.ocrUnlocked ?? false;
  }

  Future<String?> _loadCustomServerBearerKey() {
    if (_loadCustomServerBearerKeyOverride != null) {
      return _loadCustomServerBearerKeyOverride();
    }

    return _ocrAuthSecretStorage.load();
  }

  Future<void> _openProUpgradeScreen(BuildContext context, String source) {
    if (_openProUpgradeScreenOverride != null) {
      return _openProUpgradeScreenOverride(context);
    }

    return Navigator.of(context).push(proUpgradeRoute(source));
  }

  Future<void> _openSettingsScreen(BuildContext context) {
    if (_openSettingsScreenOverride != null) {
      return _openSettingsScreenOverride(context);
    }

    // The custom OCR server tile lives on the Reading settings subpage.
    return Navigator.of(context).push(
      namedRoute('reading_settings', (_) => const ReadingSettingsScreen()),
    );
  }

  Future<_ServerSetupDialogAction?> _showCustomServerRequiredDialog(
    BuildContext context,
  ) {
    return showDialog<_ServerSetupDialogAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.ocrCustomServerRequiredTitle),
        content: Text(dialogContext.l10n.ocrCustomServerRequiredBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(_ServerSetupDialogAction.cancel),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(_ServerSetupDialogAction.openSettings),
            child: Text(dialogContext.l10n.commonOpenSettings),
          ),
        ],
      ),
    );
  }

  Future<_CustomServerDialogAction?> _showCustomServerKeyRequiredDialog(
    BuildContext context,
  ) {
    return showDialog<_CustomServerDialogAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.ocrCustomServerKeyRequiredTitle),
        content: Text(dialogContext.l10n.ocrCustomServerKeyRequiredBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(_CustomServerDialogAction.cancel),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(_CustomServerDialogAction.openSettings),
            child: Text(dialogContext.l10n.commonOpenSettings),
          ),
        ],
      ),
    );
  }
}

enum _ServerSetupDialogAction { cancel, openSettings }

enum _CustomServerDialogAction { cancel, openSettings }
