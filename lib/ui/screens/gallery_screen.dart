import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../data/models/media_models.dart';
import '../../router.dart';
import '../../state/providers.dart';
import '../widgets/remote_image.dart';
import '../widgets/state_views.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key, required this.args});

  final GalleryArgs args;

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pages = PageController(initialPage: _startIndex);
  final ScrollController _thumbs = ScrollController();
  late int _index = _startIndex;
  late final AnimationController _ui = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );
  RawgMovie? _playing;

  int get _startIndex {
    final max = widget.args.urls.isEmpty ? 0 : widget.args.urls.length - 1;
    return widget.args.index.clamp(0, max);
  }

  @override
  void initState() {
    super.initState();
    final autoplay = widget.args.movie;
    if (autoplay != null) {
      _playing = autoplay;
    } else if (widget.args.urls.isEmpty && widget.args.movies.isNotEmpty) {
      _playing = widget.args.movies.first;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _thumbs.dispose();
    _ui.dispose();
    super.dispose();
  }

  void _onPageChanged(int value) {
    setState(() => _index = value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_thumbs.hasClients) return;
      final position = _thumbs.position;
      final target = (value * 80 - position.viewportDimension / 2 + 36).clamp(
        0.0,
        position.maxScrollExtent,
      );
      _thumbs.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _playMovie(RawgMovie movie) {
    setState(() => _playing = movie);
  }

  Future<void> _openTrailers() async {
    final movies = widget.args.movies;
    if (movies.length == 1) {
      _playMovie(movies.first);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (sheetContext) => SafeArea(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
              ),
              decoration: BoxDecoration(
                color: sheetContext.colors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.xl),
                ),
                border: Border.all(color: sheetContext.colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetContext.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            sheetContext.l10n.sectionVideos,
                            style: sheetContext.texts.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                          tooltip: sheetContext.l10n.close,
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: movies.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        return Material(
                          color: context.colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: RemoteImage(
                                url: movie.previewUrl,
                                tier: ImageTier.poster,
                                width: 68,
                                height: 46,
                              ),
                            ),
                            title: Text(
                              movie.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.texts.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: Palette.accent,
                            ),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              _playMovie(movie);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _share(String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      await SharePlus.instance.share(
        ShareParams(text: url, subject: widget.args.title),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorTitle)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final urls = widget.args.urls;
    final movies = widget.args.movies;
    final playing = _playing;
    final compact = MediaQuery.sizeOf(context).width < 380;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Theme(
        data: ThemeData.dark(useMaterial3: true),
        child: Stack(
          children: [
            if (urls.isEmpty && movies.isEmpty)
              Center(
                child: EmptyStateView(
                  title: l10n.errorNotFound,
                  icon: Icons.image_not_supported_outlined,
                ),
              )
            else if (playing != null)
              _TrailerPlayer(
                key: ValueKey(playing.id),
                movie: playing,
                onClose: () {
                  if (urls.isEmpty) {
                    Navigator.pop(context);
                  } else {
                    setState(() => _playing = null);
                  }
                },
                onShare: () {
                  final lowData = ref.read(settingsControllerProvider).lowData;
                  _share(lowData ? playing.lowUrl : playing.bestUrl);
                },
              )
            else
              PageView.builder(
                controller: _pages,
                itemCount: urls.length,
                onPageChanged: _onPageChanged,
                itemBuilder:
                    (context, index) => InteractiveViewer(
                      maxScale: 3.5,
                      child: RemoteImage(
                        url: urls[index],
                        tier: ImageTier.gallery,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
              ),
            if (playing == null) ...[
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => _ui.value == 1 ? _ui.reverse() : _ui.forward(),
                ),
              ),
              FadeTransition(
                opacity: _ui,
                child: IgnorePointer(
                  ignoring: _ui.isDismissed,
                  child: Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black87, Colors.transparent],
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 4, 8, 18),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                  ),
                                  tooltip: l10n.close,
                                ),
                                Expanded(
                                  child: Text(
                                    widget.args.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.texts.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (urls.isNotEmpty)
                                  IconButton(
                                    onPressed: () => _share(urls[_index]),
                                    icon: const Icon(
                                      Icons.share_outlined,
                                      color: Colors.white,
                                    ),
                                    tooltip: l10n.share,
                                  ),
                                if (urls.isNotEmpty)
                                  Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 8 : 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black38,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white24),
                                    ),
                                    child: Text(
                                      compact
                                          ? '${_index + 1}/${urls.length}'
                                          : l10n.detailScreenshotOf(
                                            _index + 1,
                                            urls.length,
                                          ),
                                      maxLines: 1,
                                      style: context.texts.labelMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xF2000000)],
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (urls.isNotEmpty) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.zoom_in_rounded,
                                        size: 15,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          l10n.galleryZoomHint,
                                          textAlign: TextAlign.center,
                                          style: context.texts.labelSmall
                                              ?.copyWith(color: Colors.white70),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (urls.length > 1) ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      height: 54,
                                      child: ListView.separated(
                                        controller: _thumbs,
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        itemCount: urls.length,
                                        separatorBuilder:
                                            (_, __) => const SizedBox(width: 8),
                                        itemBuilder: (context, index) {
                                          final selected = index == _index;
                                          return GestureDetector(
                                            onTap:
                                                () => _pages.animateToPage(
                                                  index,
                                                  duration: const Duration(
                                                    milliseconds: 220,
                                                  ),
                                                  curve: Curves.easeOut,
                                                ),
                                            child: Container(
                                              width: 72,
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color:
                                                      selected
                                                          ? Palette.accent
                                                          : Colors.white24,
                                                  width: selected ? 2 : 1,
                                                ),
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                                child: RemoteImage(
                                                  url: urls[index],
                                                  tier: ImageTier.poster,
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                                if (movies.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  FilledButton.tonalIcon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black87,
                                    ),
                                    onPressed: _openTrailers,
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: Text(l10n.detailOpenTrailer),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrailerPlayer extends ConsumerStatefulWidget {
  const _TrailerPlayer({
    super.key,
    required this.movie,
    required this.onClose,
    required this.onShare,
  });

  final RawgMovie movie;
  final VoidCallback onClose;
  final VoidCallback onShare;

  @override
  ConsumerState<_TrailerPlayer> createState() => _TrailerPlayerState();
}

class _TrailerPlayerState extends ConsumerState<_TrailerPlayer> {
  VideoPlayerController? _video;
  ChewieController? _chewie;
  Object? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    final request = ++_request;
    _chewie?.dispose();
    _video?.dispose();
    setState(() {
      _chewie = null;
      _video = null;
      _error = null;
    });

    final lowData = ref.read(settingsControllerProvider).lowData;
    final url = lowData ? widget.movie.lowUrl : widget.movie.bestUrl;
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null) {
      setState(() => _error = widget.movie.name);
      return;
    }
    final video = VideoPlayerController.networkUrl(uri);
    try {
      await video.initialize().timeout(const Duration(seconds: 20));
      if (!mounted || request != _request) {
        video.dispose();
        return;
      }
      setState(() {
        _video = video;
        _chewie = ChewieController(
          videoPlayerController: video,
          autoPlay: true,
          looping: false,
          aspectRatio: video.value.aspectRatio,
        );
      });
    } catch (error) {
      video.dispose();
      if (mounted && request == _request) setState(() => _error = error);
    }
  }

  void _retry() => unawaited(_start());

  @override
  void dispose() {
    _chewie?.dispose();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chewie = _chewie;

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: EmptyStateView(
            title: l10n.detailNoTrailer,
            icon: Icons.movie_filter_outlined,
            action: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.retry),
                ),
                TextButton(onPressed: widget.onClose, child: Text(l10n.close)),
              ],
            ),
          ),
        ),
      );
    }
    if (chewie == null) return const LoadingView();

    return Center(
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    tooltip: l10n.close,
                  ),
                  Expanded(
                    child: Text(
                      widget.movie.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onShare,
                    icon: const Icon(Icons.share_outlined, color: Colors.white),
                    tooltip: l10n.share,
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: Chewie(controller: chewie)),
        ],
      ),
    );
  }
}
