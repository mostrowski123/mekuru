import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:mekuru/core/platform/ios_sandbox_refund.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/settings/data/services/ocr_server_config.dart'
    as ocr_server_config;
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/ocr_attributions.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/widgets/scroll_end_inset.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/services/ocr_account_link_service.dart';
import '../../data/services/ocr_billing_client.dart';
import '../../data/services/ocr_store_service.dart';
import '../providers/pro_access_provider.dart';
import '../widgets/local_ocr_widgets.dart';

/// Why a Pro purchase, restore or check failed, in the user's language;
/// null for an error with no wording of its own.
String? describeBillingError(AppLocalizations l, Object error) {
  return switch (error) {
    OcrBillingException(:final code) => switch (code) {
      'network_unavailable' => l.proErrorOffline,
      'auth_required' => l.proErrorSignInRequired,
      'app_check_required' ||
      'app_check_rate_limited' ||
      'app_check_attestation_failed' => l.proErrorAppCheck,
      'platform_unsupported' => l.proErrorPurchasesUnavailable,
      'purchase_stream_error' ||
      'store_query_failed' ||
      'store_product_missing' ||
      'restore_query_failed' ||
      'purchase_token_missing' => l.proErrorStore(store: storeName),
      'purchase_not_started' => l.proErrorPurchaseNotStarted,
      'purchase_timeout' => l.proErrorPurchaseTimeout(store: storeName),
      'purchase_pending' => l.proPurchasePending,
      'payment_declined' => l.proErrorPaymentDeclined,
      'purchase_cancelled' => l.proErrorPurchaseCancelled,
      // already_owned: Play's cache was refreshed by then, so Restore finds it.
      'already_owned' ||
      'purchase_delivery_failed' ||
      'purchase_verify_failed' => l.proErrorPurchaseNotConfirmed,
      // The billing server's own codes.
      _ => null,
    },
    AccountLinkCancelledException() => l.proErrorSignInCancelled,
    FirebaseAuthException(code: 'too-many-requests') =>
      l.proErrorTooManySignIns,
    FirebaseAuthException() => l.ocrErrorSignInFailed,
    // App Check rate limiting or a failed attestation.
    FirebaseException(:final code, :final message)
        when code == 'too-many-requests' ||
            (message ?? '').toLowerCase().contains('too many attempts') ||
            (message ?? '').toLowerCase().contains('app attestation failed') =>
      l.proErrorAppCheck,
    _ => null,
  };
}

/// The Pro screen's line when whether the user owns Pro could not be
/// checked: why, when [describeBillingError] knows, else that it could not.
String proAccessCheckFailed(AppLocalizations l, Object error) =>
    describeBillingError(l, error) ?? l.proErrorLoadAccess;

class ProUpgradeSnapshot {
  final bool isUnlocked;
  final String? priceLabel;
  final String Function(AppLocalizations l10n)? errorMessage;
  final bool servicesAvailable;

  const ProUpgradeSnapshot({
    required this.isUnlocked,
    required this.servicesAvailable,
    this.priceLabel,
    this.errorMessage,
  });
}

class ProUpgradeScreen extends ConsumerStatefulWidget {
  const ProUpgradeScreen({
    super.key,
    this.loadSnapshot,
    this.purchaseUpgrade,
    this.restoreUpgrade,
    this.openSelfHostRepo,
    this.launchExternalUrl,
    this.forceServicesAvailable,
    this.canRequestSandboxRefund,
    required this.source,
  });

  final Future<ProUpgradeSnapshot> Function()? loadSnapshot;
  final Future<ProUpgradeSnapshot> Function()? purchaseUpgrade;
  final Future<ProUpgradeSnapshot> Function()? restoreUpgrade;
  final Future<void> Function()? openSelfHostRepo;

  /// Test seam for the model repository links; production launches the URL.
  final Future<void> Function(Uri url)? launchExternalUrl;
  final bool? forceServicesAvailable;

  /// Test seam for the testers' refund button; production asks StoreKit.
  final Future<bool> Function()? canRequestSandboxRefund;

  /// Where the screen was opened from, for usage telemetry (enum-like value,
  /// e.g. 'manga_reader' or 'ocr_setup'). Required: an unattributed view
  /// answers nothing about which gate drives upgrades.
  final String source;

  @override
  ConsumerState<ProUpgradeScreen> createState() => _ProUpgradeScreenState();
}

class _ProUpgradeScreenState extends ConsumerState<ProUpgradeScreen> {
  static const _confettiShownKey = 'pro_confetti_shown';

  final OcrBillingClient _billingClient = OcrBillingClient();
  final OcrStoreService _storeService = OcrStoreService.instance;
  late final ConfettiController _confettiController;

  bool _isLoading = true;
  bool _isBusy = false;
  bool _canTestRefund = false;
  ProUpgradeSnapshot _snapshot = const ProUpgradeSnapshot(
    isUnlocked: false,
    servicesAvailable: true,
  );

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _storeService.onLateDelivery = _handleLateDelivery;
    logUsage('pro.upgrade_screen_shown', attrs: {'source': widget.source});
    unawaited(_loadSnapshot());
    unawaited(_checkSandboxRefund());
  }

  @override
  void dispose() {
    _storeService.onLateDelivery = null;
    _confettiController.dispose();
    _billingClient.dispose();
    super.dispose();
  }

  void _handleLateDelivery(PurchaseGrantResult result) {
    if (!mounted) return;
    final wasUnlocked = _snapshot.isUnlocked;
    setState(() {
      _snapshot = ProUpgradeSnapshot(
        isUnlocked: result.ocrUnlocked,
        priceLabel: _snapshot.priceLabel,
        servicesAvailable: _snapshot.servicesAvailable,
      );
    });
    ref.invalidate(proUnlockedProvider);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.proPurchaseConfirmed)));
    if (!wasUnlocked && result.ocrUnlocked) {
      logUsage('pro.purchase_completed', attrs: {'source': widget.source});
      unawaited(_maybeShowConfetti());
    }
  }

  Future<void> _loadSnapshot() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    final snapshot = widget.loadSnapshot != null
        ? await widget.loadSnapshot!()
        : await _loadSnapshotDefault();

    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _isLoading = false;
    });
  }

  Future<void> _checkSandboxRefund() async {
    final check =
        widget.canRequestSandboxRefund ??
        () => canRequestSandboxRefund(proUnlockProductId);
    final canTestRefund = await check();
    if (mounted) setState(() => _canTestRefund = canTestRefund);
  }

  // Runs synchronously from initState, so it must stay context-free; the
  // store-unavailable message is localized in build() instead.
  Future<ProUpgradeSnapshot> _loadSnapshotDefault() async {
    String Function(AppLocalizations l10n)? errorMessage;
    String? priceLabel;

    try {
      await _storeService.initialize();
    } catch (e) {
      logFailure('pro.store_init_failed', e);
      errorMessage ??= (l) =>
          describeBillingError(l, e) ?? l.proErrorStore(store: storeName);
    }

    final servicesAvailable =
        widget.forceServicesAvailable ?? _storeService.isStoreAvailable;

    final localStatus = await _billingClient.readLastKnownStatus();
    var unlocked = localStatus?.ocrUnlocked ?? false;

    if (servicesAvailable) {
      try {
        final status = await _billingClient.refreshStatusIfAuthenticated(
          forceRefresh: localStatus == null || !unlocked,
        );
        unlocked = status?.ocrUnlocked ?? unlocked;
      } catch (e) {
        logFailure('pro.access_check_failed', e);
        if (!unlocked) errorMessage ??= (l) => proAccessCheckFailed(l, e);
      }

      try {
        final products = await _storeService.queryProducts(
          ocrVisibleProductIds,
        );
        priceLabel = products[proUnlockProductId]?.price;
      } catch (e) {
        logFailure('pro.price_load_failed', e);
        errorMessage ??= (l) =>
            describeBillingError(l, e) ?? l.proErrorStore(store: storeName);
      }
    }

    return ProUpgradeSnapshot(
      isUnlocked: unlocked,
      priceLabel: priceLabel,
      errorMessage: errorMessage,
      servicesAvailable: servicesAvailable,
    );
  }

  Future<void> _runBusyAction(
    Future<ProUpgradeSnapshot> Function() action,
  ) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final wasUnlocked = _snapshot.isUnlocked;
      final snapshot = await action();
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
      });
      ref.invalidate(proUnlockedProvider);

      if (!wasUnlocked && snapshot.isUnlocked) {
        unawaited(_maybeShowConfetti());
      }
    } catch (e) {
      if (!mounted) return;
      final isPending =
          e is OcrBillingException && e.code == 'purchase_pending';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            describeBillingError(context.l10n, e) ??
                context.l10n.serverErrorUnknown,
          ),
          duration: isPending
              ? const Duration(seconds: 5)
              : const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
        unawaited(_checkSandboxRefund());
      }
    }
  }

  Future<void> _handlePurchase() {
    // On every step, so a sale can be traced to the screen that led to it.
    final source = {'source': widget.source};
    logUsage('pro.purchase_started', attrs: source);
    final wasUnlocked = _snapshot.isUnlocked;
    return _runBusyAction(() async {
      try {
        final snapshot = await (widget.purchaseUpgrade ?? _purchaseDefault)();
        if (!wasUnlocked && snapshot.isUnlocked) {
          logUsage('pro.purchase_completed', attrs: source);
        }
        return snapshot;
      } catch (e) {
        final cancellationStage = userCancellationStage(e);
        if (cancellationStage != null) {
          logUsage(
            'pro.purchase_cancelled',
            attrs: {...source, 'stage': cancellationStage},
          );
        } else if (e is! OcrBillingException || e.code != 'purchase_pending') {
          // Pending purchases resolve later via the late-delivery callback.
          logFailure('pro.purchase_failed', e, attrs: source);
        }
        rethrow;
      }
    });
  }

  Future<void> _handleRestore() {
    return _runBusyAction(() async {
      try {
        final snapshot = await (widget.restoreUpgrade ?? _restoreDefault)();
        // `owned`: whether Restore found Pro; `ok` alone only means no error.
        logUsage(
          'pro.restore',
          attrs: {'result': 'ok', 'owned': snapshot.isUnlocked},
        );
        if (!snapshot.isUnlocked && mounted) {
          // Without this the screen just stays locked and users keep tapping.
          final l10n = context.l10n;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(switch (wording) {
                Wording.android => l10n.proRestoreNothingFound,
                Wording.ios => l10n.proRestoreNothingFoundIos,
              }),
            ),
          );
        }
        return snapshot;
      } catch (e) {
        final cancelled = userCancellationStage(e) != null;
        logUsage(
          'pro.restore',
          attrs: {'result': cancelled ? 'cancelled' : 'error'},
        );
        if (!cancelled) logFailure('pro.restore_failed', e);
        rethrow;
      }
    });
  }

  /// Testers only (see [canRequestSandboxRefund]), hence the English text.
  Future<void> _handleSandboxRefund() {
    return _runBusyAction(() async {
      try {
        if (await requestSandboxRefund(proUnlockProductId)) {
          // The revocation also arrives on the purchase stream, possibly
          // after this query; then Pro is gone the next time the screen opens.
          await _storeService.syncOwnedPurchases();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sandbox refund requested')),
            );
          }
        }
        return await _loadSnapshotDefault();
      } catch (e) {
        logFailure('pro.sandbox_refund_failed', e);
        rethrow;
      }
    });
  }

  Future<void> _maybeShowConfetti() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_confettiShownKey) ?? false) return;
    await prefs.setBool(_confettiShownKey, true);
    if (!mounted) return;
    _confettiController.play();
  }

  Future<ProUpgradeSnapshot> _purchaseDefault() async {
    final result = await _storeService.purchaseProduct(proUnlockProductId);
    return ProUpgradeSnapshot(
      isUnlocked: result.ocrUnlocked,
      priceLabel: _snapshot.priceLabel,
      servicesAvailable: _snapshot.servicesAvailable,
    );
  }

  Future<ProUpgradeSnapshot> _restoreDefault() async {
    final result = await _storeService.restorePurchases();
    return ProUpgradeSnapshot(
      isUnlocked: result.ocrUnlocked,
      priceLabel: _snapshot.priceLabel,
      servicesAvailable: _snapshot.servicesAvailable,
    );
  }

  Future<void> _openModelRepo(Uri url) async {
    if (widget.launchExternalUrl != null) {
      await widget.launchExternalUrl!(url);
      return;
    }
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _openSelfHostRepo() async {
    if (widget.openSelfHostRepo != null) {
      await widget.openSelfHostRepo!();
      return;
    }

    await launchUrl(
      Uri.parse(ocr_server_config.mekuruOcrRepoUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final buttonLabel = _snapshot.priceLabel == null
        ? l10n.proUnlock
        : l10n.proUnlockWithPrice(price: _snapshot.priceLabel!);
    // Mirrors the pre-existing precedence: on a locked install without Play
    // billing, the unavailable notice wins over any load error.
    final errorMessage = !_snapshot.servicesAvailable && !_snapshot.isUnlocked
        ? l10n.settingsProUnavailableSubtitle
        : _snapshot.errorMessage?.call(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.proTitle)),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    16 + scrollEndInset(context),
                  ),
                  children: [
                    if (_snapshot.isUnlocked) ...[
                      Card(
                        color: theme.colorScheme.primaryContainer,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          leading: Icon(
                            Icons.verified,
                            size: 40,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                          title: Text(
                            l10n.proActiveTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          subtitle: Text(
                            l10n.proActiveSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                      if (_canTestRefund) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _isBusy ? null : _handleSandboxRefund,
                          icon: const Icon(Icons.bug_report_outlined),
                          label: const Text('Sandbox test: request refund'),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.proUnlockOnceTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Chip(
                                  avatar: Icon(
                                    _snapshot.isUnlocked
                                        ? Icons.lock_open_outlined
                                        : Icons.lock_outline,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _snapshot.isUnlocked
                                        ? l10n.proStatusUnlocked
                                        : l10n.proStatusLocked,
                                  ),
                                ),
                                Text(
                                  l10n.proUnlockDescription,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: !_snapshot.servicesAvailable || _isBusy
                                  ? null
                                  : () => _handleRestore(),
                              icon: const Icon(Icons.refresh),
                              label: Text(l10n.proRestorePurchase),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _ProFeatureCard(
                      icon: Icons.crop,
                      title: l10n.proFeatureAutoCropTitle,
                      description: l10n.proFeatureAutoCropDescription,
                    ),
                    const SizedBox(height: 12),
                    _ProFeatureCard(
                      icon: Icons.highlight,
                      title: l10n.proFeatureHighlightsTitle,
                      description: l10n.proFeatureHighlightsDescription,
                    ),
                    // iOS reads pages with Apple Vision: no model pack, so
                    // none of the Android card's model links or speed test.
                    if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                      const SizedBox(height: 12),
                      _ProFeatureCard(
                        icon: Icons.offline_bolt_outlined,
                        title: l10n.proFeatureLocalOcrTitle,
                        description: l10n.proFeatureLocalOcrDescriptionIos,
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      _ProFeatureCard(
                        icon: Icons.offline_bolt_outlined,
                        title: l10n.proFeatureLocalOcrTitle,
                        description: l10n.proFeatureLocalOcrDescription,
                        footer: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Proper names, shared with the Downloads attributions.
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _openModelRepo(
                                    Uri.parse(OcrAttributions.mangaOcrRepoUrl),
                                  ),
                                  icon: const Icon(Icons.open_in_new),
                                  label: const Text('manga-ocr'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _openModelRepo(
                                    Uri.parse(OcrAttributions.detectorRepoUrl),
                                  ),
                                  icon: const Icon(Icons.open_in_new),
                                  label: const Text('Comic Text Detector'),
                                ),
                              ],
                            ),
                            // The speed test needs the models: the tile
                            // offers their download, then the test.
                            if (!ref.watch(lowRamModeProvider))
                              const LocalOcrDownloadTile(),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _ProFeatureCard(
                      icon: Icons.document_scanner_outlined,
                      title: l10n.proFeatureCustomOcrTitle,
                      description: l10n.proFeatureCustomOcrDescription,
                      trailing: TextButton.icon(
                        onPressed: _openSelfHostRepo,
                        icon: const Icon(Icons.open_in_new),
                        label: Text(l10n.proServerRepo),
                      ),
                    ),
                    if (!_snapshot.isUnlocked) ...[
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: !_snapshot.servicesAvailable || _isBusy
                              ? null
                              : () => _handlePurchase(),
                          child: _isBusy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(buttonLabel),
                        ),
                      ),
                    ],
                  ],
                ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              maxBlastForce: 30,
              minBlastForce: 10,
              gravity: 0.15,
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.secondary,
                theme.colorScheme.tertiary,
                Colors.amber,
                Colors.pinkAccent,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The Pro screen's route; [source] names the gate that opened it.
Route<void> proUpgradeRoute(String source) =>
    namedRoute<void>('pro_upgrade', (_) => ProUpgradeScreen(source: source));

Future<void> openProUpgrade(
  BuildContext context, {
  required String source,
}) async {
  // Resolved before the push: the caller (e.g. a sheet) can unmount while
  // the Pro screen is up.
  final container = ProviderScope.containerOf(context, listen: false);
  await Navigator.of(context).push(proUpgradeRoute(source));
  container.invalidate(proUnlockedProvider);
}

class _ProFeatureCard extends StatelessWidget {
  const _ProFeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    this.trailing,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String description;

  /// Sits in the title row; keep it small.
  final Widget? trailing;

  /// Rendered under the description, full width.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trailing = this.trailing;
    final footer = this.footer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ...switch (trailing) {
                  final trailing? => [trailing],
                  null => const <Widget>[],
                },
              ],
            ),
            const SizedBox(height: 8),
            Text(description, style: theme.textTheme.bodyMedium),
            if (footer != null) ...[const SizedBox(height: 12), footer],
          ],
        ),
      ),
    );
  }
}
