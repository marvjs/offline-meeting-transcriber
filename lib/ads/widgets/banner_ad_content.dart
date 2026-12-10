import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide ProgressIndicator;
import 'package:app_ui/app_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:platform/platform.dart' as platform;
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'ads_retry_policy.dart';
import 'banner_ad_size.dart';

/// {@template banner_ad_failed_to_load_exception}
/// An exception thrown when loading a banner ad fails.
/// {@endtemplate}
class BannerAdFailedToLoadException implements Exception {
  /// {@macro banner_ad_failed_to_load_exception}
  BannerAdFailedToLoadException(this.error);

  /// The error which was caught.
  final Object error;
}

/// {@template banner_ad_failed_to_get_size_exception}
/// An exception thrown when getting a banner ad size fails.
/// {@endtemplate}
class BannerAdFailedToGetSizeException implements Exception {
  /// {@macro banner_ad_failed_to_get_size_exception}
  BannerAdFailedToGetSizeException();
}

/// Signature for [BannerAd] builder.
typedef BannerAdBuilder =
    BannerAd Function({
      required AdSize size,
      required String adUnitId,
      required BannerAdListener listener,
      required AdRequest request,
    });

/// Signature for [AnchoredAdaptiveBannerAdSize] provider.
typedef AnchoredAdaptiveAdSizeProvider =
    Future<AnchoredAdaptiveBannerAdSize?> Function(
      Orientation orientation,
      int width,
    );

/// {@template banner_ad_content}
/// A reusable content of a banner ad.
/// {@endtemplate}
class BannerAdContent extends StatefulWidget {
  /// {@macro banner_ad_content}
  const BannerAdContent({
    required this.size,
    this.adFailedToLoadTitle,
    this.adsRetryPolicy = const AdsRetryPolicy(),
    this.anchoredAdaptiveWidth,
    this.adUnitId,
    this.adBuilder = BannerAd.new,
    this.anchoredAdaptiveAdSizeProvider =
        AdSize.getAnchoredAdaptiveBannerAdSize,
    this.currentPlatform = const platform.LocalPlatform(),
    this.onAdLoaded,
    this.showProgressIndicator = true,
    super.key,
  });

  /// The size of this banner ad.
  final BannerAdSize size;

  /// The title displayed when this ad fails to load.
  final String? adFailedToLoadTitle;

  /// The retry policy for loading ads.
  final AdsRetryPolicy adsRetryPolicy;

  /// The width of this banner ad for [BannerAdSize.anchoredAdaptive].
  ///
  /// Defaults to the width of the device.
  final int? anchoredAdaptiveWidth;

  /// The unit id of this banner ad.
  ///
  /// Defaults to [androidTestUnitId] on Android
  /// and [iosTestUnitAd] on iOS.
  final String? adUnitId;

  /// The builder of this banner ad.
  final BannerAdBuilder adBuilder;

  /// The provider for this banner ad for [BannerAdSize.anchoredAdaptive].
  final AnchoredAdaptiveAdSizeProvider anchoredAdaptiveAdSizeProvider;

  /// The current platform where this banner ad is displayed.
  final platform.Platform currentPlatform;

  /// Called once when this banner ad loads.
  final VoidCallback? onAdLoaded;

  /// Whether the progress indicator should be shown when the ad is loading.
  ///
  /// Defaults to true.
  final bool showProgressIndicator;

  /// The Android test unit id of this banner ad.
  @visibleForTesting
  static const androidTestUnitId = 'ca-app-pub-3940256099942544/6300978111';

  /// The iOS test unit id of this banner ad.
  @visibleForTesting
  static const iosTestUnitAd = 'ca-app-pub-3940256099942544/2934735716';

  /// The size values of this banner ad.
  ///
  /// The width of [BannerAdSize.anchoredAdaptive] depends on
  /// [anchoredAdaptiveWidth] and is defined in
  /// [_BannerAdContentState._getAnchoredAdaptiveAdSize].
  /// The height of such an ad is determined by Google.
  static const _sizeValues = <BannerAdSize, AdSize>{
    BannerAdSize.normal: AdSize.banner,
    BannerAdSize.large: AdSize.mediumRectangle,
    BannerAdSize.extraLarge: AdSize(width: 300, height: 600),
  };

  @override
  State<BannerAdContent> createState() => _BannerAdContentState();
}

class _BannerAdContentState extends State<BannerAdContent>
    with AutomaticKeepAliveClientMixin {
  BannerAd? _ad;
  AdSize? _adSize;
  bool _adLoaded = false;
  bool _adFailedToLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_loadAd());
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final adFailedToLoadTitle = widget.adFailedToLoadTitle;
    return SizedBox(
      key: const Key('bannerAdContent_sizedBox'),
      width: (_adSize?.width ?? 0).toDouble(),
      height: (_adSize?.height ?? 0).toDouble(),
      child: Center(
        child: _adLoaded
            ? (kIsWeb
                  // 🔥 WEB FIX 3: Render a mock banner instead of AdWidget
                  ? _WebMockBannerAd(
  size: widget.size,
)
                  : AdWidget(ad: _ad!))
            : _adFailedToLoad && adFailedToLoadTitle != null
            ? Text(adFailedToLoadTitle)
            : widget.showProgressIndicator
            ? const AppProgressIndicator(color: AppColors.transparent)
            : const SizedBox(),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _loadAd() async {
    AdSize? adSize;

    if (kIsWeb) {
      adSize = BannerAdContent._sizeValues[widget.size] ?? AdSize.banner;
    } else if (widget.size == BannerAdSize.anchoredAdaptive) {
      adSize = await _getAnchoredAdaptiveAdSize();
    } else {
      adSize = BannerAdContent._sizeValues[widget.size];
    }

    setState(() => _adSize = adSize);

    if (_adSize == null) {
      return _reportError(
        BannerAdFailedToGetSizeException(),
        StackTrace.current,
      );
    }

    await _loadAdInstance();
  }

  Future<void> _loadAdInstance({int retry = 0}) async {
    if (!mounted) return;

    // 🔥 WEB FIX 2: Skip real loading, instantly trigger success callback
    if (kIsWeb) {
      setState(() => _adLoaded = true);
      widget.onAdLoaded?.call();
      return;
    }

    try {
      final adCompleter = Completer<Ad>();

      setState(
        () => _ad = widget.adBuilder(
          adUnitId:
              widget.adUnitId ??
              (widget.currentPlatform.isAndroid
                  ? BannerAdContent.androidTestUnitId
                  : BannerAdContent.iosTestUnitAd),
          request: const AdRequest(),
          size: _adSize!,
          listener: BannerAdListener(
            onAdLoaded: adCompleter.complete,
            onAdFailedToLoad: (_, error) {
              adCompleter.completeError(error);
            },
          ),
        )..load(),
      );

      _onAdLoaded(await adCompleter.future);
    } catch (error, stackTrace) {
      _reportError(BannerAdFailedToLoadException(error), stackTrace);

      if (retry < widget.adsRetryPolicy.maxRetryCount) {
        final nextRetry = retry + 1;
        await Future<void>.delayed(
          widget.adsRetryPolicy.getIntervalForRetry(nextRetry),
        );
        return _loadAdInstance(retry: nextRetry);
      } else {
        if (mounted) setState(() => _adFailedToLoad = true);
      }
    }
  }

  void _onAdLoaded(Ad ad) {
    if (mounted) {
      setState(() {
        _ad = ad as BannerAd;
        _adLoaded = true;
      });
      widget.onAdLoaded?.call();
    }
  }

  /// Returns an ad size for [BannerAdSize.anchoredAdaptive].
  ///
  /// Only supports the portrait mode.
  Future<AnchoredAdaptiveBannerAdSize?> _getAnchoredAdaptiveAdSize() async {
    final adWidth =
        widget.anchoredAdaptiveWidth ??
        MediaQuery.of(context).size.width.truncate();
    return widget.anchoredAdaptiveAdSizeProvider(Orientation.portrait, adWidth);
  }

  void _reportError(Object exception, StackTrace stackTrace) =>
      FlutterError.reportError(
        FlutterErrorDetails(exception: exception, stack: stackTrace),
      );
}

class _WebMockBannerAd extends StatelessWidget {
  const _WebMockBannerAd({
    required this.size,
  });

  final BannerAdSize size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isCompact = size == BannerAdSize.normal ||
        size == BannerAdSize.anchoredAdaptive;

    return Semantics(
      container: true,
      image: true,
      label: '${l10n.webMockBannerAdLabel}. '
          '${l10n.webMockBannerAdTitle}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          isCompact ? AppSpacing.sm : AppSpacing.lg,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            border: Border.all(
              color: colorScheme.outlineVariant,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _WebMockBannerBackground(
                size: size,
                colorScheme: colorScheme,
              ),
              Padding(
                padding: _contentPadding,
                child: isCompact
                    ? _CompactWebMockBannerContent(
                        title: l10n.webMockBannerAdTitle,
                        colorScheme: colorScheme,
                        textTheme: theme.textTheme,
                      )
                    : _ExpandedWebMockBannerContent(
                        size: size,
                        title: l10n.webMockBannerAdTitle,
                        description: l10n.webMockBannerAdDescription,
                        actionLabel: l10n.webMockBannerAdAction,
                        colorScheme: colorScheme,
                        textTheme: theme.textTheme,
                      ),
              ),
              PositionedDirectional(
                top: AppSpacing.xs,
                end: AppSpacing.xs,
                child: _WebMockAdvertisementLabel(
                  label: l10n.webMockBannerAdLabel,
                  colorScheme: colorScheme,
                  textTheme: theme.textTheme,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  EdgeInsetsGeometry get _contentPadding {
    return switch (size) {
      BannerAdSize.normal => const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.xlg,
          AppSpacing.xs,
        ),
      BannerAdSize.anchoredAdaptive =>
        const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xlg,
          AppSpacing.sm,
        ),
      BannerAdSize.large => const EdgeInsets.all(AppSpacing.lg),
      BannerAdSize.extraLarge => const EdgeInsets.all(AppSpacing.xlg),
    };
  }
}

class _WebMockBannerBackground extends StatelessWidget {
  const _WebMockBannerBackground({
    required this.size,
    required this.colorScheme,
  });

  final BannerAdSize size;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final decorationSize = switch (size) {
      BannerAdSize.normal => 86.0,
      BannerAdSize.anchoredAdaptive => 96.0,
      BannerAdSize.large => 150.0,
      BannerAdSize.extraLarge => 190.0,
    };

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          PositionedDirectional(
            top: -34,
            end: -22,
            child: Container(
              width: decorationSize,
              height: decorationSize,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(
                  alpha: 0.72,
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -46,
            start: -28,
            child: Container(
              width: decorationSize * 0.82,
              height: decorationSize * 0.82,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withValues(
                  alpha: 0.54,
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactWebMockBannerContent extends StatelessWidget {
  const _CompactWebMockBannerContent({
    required this.title,
    required this.colorScheme,
    required this.textTheme,
  });

  final String title;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _WebMockBannerMark(
          colorScheme: colorScheme,
          size: 34,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Icon(
          Icons.arrow_forward_rounded,
          size: 18,
          color: colorScheme.primary,
        ),
      ],
    );
  }
}

class _ExpandedWebMockBannerContent extends StatelessWidget {
  const _ExpandedWebMockBannerContent({
    required this.size,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.colorScheme,
    required this.textTheme,
  });

  final BannerAdSize size;
  final String title;
  final String description;
  final String actionLabel;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final isExtraLarge = size == BannerAdSize.extraLarge;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _WebMockBannerMark(
            colorScheme: colorScheme,
            size: isExtraLarge ? 72 : 58,
          ),
        ),
        SizedBox(
          height: isExtraLarge ? AppSpacing.xlg : AppSpacing.lg,
        ),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: isExtraLarge
              ? textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.35,
                )
              : textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          description,
          maxLines: isExtraLarge ? 4 : 3,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            actionLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _WebMockBannerMark extends StatelessWidget {
  const _WebMockBannerMark({
    required this.colorScheme,
    required this.size,
  });

  final ColorScheme colorScheme;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        Icons.campaign_rounded,
        size: size * 0.52,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}

class _WebMockAdvertisementLabel extends StatelessWidget {
  const _WebMockAdvertisementLabel({
    required this.label,
    required this.colorScheme,
    required this.textTheme,
  });

  final String label;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 92),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}