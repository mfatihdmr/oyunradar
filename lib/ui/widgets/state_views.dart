import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import 'app_ui.dart';

String describeError(BuildContext context, Object error) {
  final l10n = context.l10n;
  return switch (error) {
    BackendNotConfiguredException() => l10n.errorBackendMissing,
    AuthException() => l10n.errorAuth,
    NotFoundException() => l10n.errorNotFound,
    ApiTimeoutException() => l10n.errorTimeout,
    RateLimitedException() => l10n.errorRateLimited,
    NetworkException() => l10n.errorNetwork,
    ServerException() =>
      error.statusCode == 503 ? l10n.errorQuota : l10n.errorTitle,
    _ => AppConfig.verboseErrors ? '$error' : l10n.commonError,
  };
}

bool _isQuota(Object error) =>
    error is RateLimitedException ||
    (error is ServerException && error.statusCode == 503);

class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.error,
    this.onRetry,
    this.compact = false,
  });

  final Object error;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final quota = _isQuota(error);
    final backendMissing = error is BackendNotConfiguredException;
    return EmptyStateView(
      icon: quota ? Icons.hourglass_bottom_outlined : Icons.cloud_off_outlined,
      title: quota ? context.l10n.errorQuota : describeError(context, error),
      hint:
          backendMissing
              ? context.l10n.errorBackendMissingHint
              : (quota ? null : context.l10n.errorTitle),
      accent: quota ? Palette.gold : Palette.accent,
      compact: compact,
      action:
          onRetry == null || backendMissing
              ? null
              : FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.retry),
              ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    this.icon = Icons.search_outlined,
    this.hint,
    this.action,
    this.compact = false,
    this.accent = Palette.accent,
  });

  final String title;
  final IconData icon;
  final String? hint;
  final Widget? action;
  final bool compact;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 20,
        vertical: compact ? 14 : 28,
      ),
      child: AppSurface(
        padding: EdgeInsets.all(compact ? 18 : 24),
        accentBorder: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconBadge(
              icon: icon,
              size: compact ? 42 : 56,
              color: accent,
              solid: true,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: (compact ? texts.titleMedium : texts.titleLarge)?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: 8),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Palette.accent.withValues(alpha: 0.18),
                    Palette.accentAlt.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Palette.accent.withValues(alpha: 0.24),
                ),
              ),
              child: const Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.6),
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 14),
              Text(message!, style: context.texts.labelMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = 12});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor:
          context.isDark
              ? Palette.darkSurfaceHigh
              : context.colors.surfaceContainerHighest,
      highlightColor:
          context.isDark ? const Color(0xFF2A2938) : const Color(0xFFF8F7FC),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class ShelfSkeleton extends StatelessWidget {
  const ShelfSkeleton({super.key, this.title = '', this.count = 4});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 10),
          child: SkeletonBox(width: 150, height: 18, radius: 8),
        ),
        SizedBox(
          height: 262,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: count,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder:
                (_, __) => const SkeletonBox(
                  width: 144,
                  height: 254,
                  radius: AppRadii.lg,
                ),
          ),
        ),
      ],
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Palette.danger.withValues(alpha: context.isDark ? 0.12 : 0.08),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Palette.danger.withValues(alpha: 0.22)),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Palette.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 15,
                    color: Palette.danger,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.networkBanner,
                    style: context.texts.labelMedium?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoadMoreTile extends StatelessWidget {
  const LoadMoreTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      ),
    );
  }
}

class EndOfListTile extends StatelessWidget {
  const EndOfListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: context.colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                context.l10n.endOfList,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.texts.labelSmall?.copyWith(
                  color: context.colors.outline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: context.colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}
