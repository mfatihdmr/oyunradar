import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/rawg_image.dart';
import '../../state/providers.dart';

enum ImageTier {
  /// Grid art (200 px) - used by posters, tiles and suggestion rows.
  poster,

  /// Hero / detail art; follows the image quality setting.
  card,

  /// Full screen gallery.
  gallery,
}

class RemoteImage extends ConsumerStatefulWidget {
  const RemoteImage({
    super.key,
    required this.url,
    this.tier = ImageTier.card,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 0,
  });

  final String? url;
  final ImageTier tier;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  @override
  ConsumerState<RemoteImage> createState() => _RemoteImageState();
}

class _RemoteImageState extends ConsumerState<RemoteImage> {
  String? _signature;
  int _attempt = 0;
  int _retry = 0;
  bool _failed = false;

  int _targetWidth(AppSettings settings) => switch (widget.tier) {
    ImageTier.poster => RawgImage.gridWidth,
    ImageTier.card => settings.imageWidth,
    ImageTier.gallery =>
      settings.lowData ? RawgImage.cardWidth : RawgImage.galleryWidth,
  };

  void _resetIfChanged(List<String> candidates) {
    final signature = candidates.join('\n');
    if (_signature == signature) return;
    _signature = signature;
    _attempt = 0;
    _failed = false;
  }

  void _onImageError(int candidateCount) {
    if (!mounted) return;
    setState(() {
      if (_attempt + 1 < candidateCount) {
        _attempt++;
      } else {
        _failed = true;
      }
    });
  }

  void _retryImage() {
    setState(() {
      _attempt = 0;
      _failed = false;
      _retry++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final candidates = RawgImage.fallbackChain(
      widget.url,
      preferredWidth: _targetWidth(settings),
    );
    _resetIfChanged(candidates);
    final placeholder = _Placeholder(
      width: widget.width,
      height: widget.height,
      radius: widget.radius,
    );
    if (candidates.isEmpty) return placeholder;

    final attempt = _attempt;
    final image = CachedNetworkImage(
      key: ValueKey('${candidates[attempt]}#$_retry'),
      imageUrl: candidates[attempt],
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (_, __) => placeholder,
      errorListener: (_) {
        if (attempt == _attempt) _onImageError(candidates.length);
      },
      errorWidget:
          (_, __, ___) => _Placeholder(
            width: widget.width,
            height: widget.height,
            radius: widget.radius,
            onRetry: _failed ? _retryImage : null,
          ),
    );

    if (widget.radius <= 0) return image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: image,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.width, this.height, this.radius = 0, this.onRetry});

  final double? width;
  final double? height;
  final double radius;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final content =
        onRetry == null
            ? RawgImage.errorPlaceholder(context, height: height ?? 80)
            : Icon(
              Icons.refresh_rounded,
              size: height != null && height! < 80 ? 20 : 30,
              color: context.colors.outline,
            );
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
      child:
          onRetry == null
              ? content
              : Semantics(
                button: true,
                label: context.l10n.retry,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRetry,
                  child: Center(child: content),
                ),
              ),
    );
  }
}

/// Circular logo used by stores, genres and platforms.
class RemoteAvatar extends StatelessWidget {
  const RemoteAvatar({super.key, this.url, this.size = 48, this.fallbackIcon});

  final String? url;
  final double size;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Palette.accent.withValues(alpha: 0.65),
            Palette.accentAlt.withValues(alpha: 0.55),
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child:
            url == null
                ? Icon(
                  fallbackIcon ?? Icons.games_outlined,
                  size: size * 0.42,
                  color: context.colors.primary,
                )
                : RemoteImage(
                  url: url,
                  tier: ImageTier.poster,
                  fit: BoxFit.cover,
                ),
      ),
    );
  }
}
