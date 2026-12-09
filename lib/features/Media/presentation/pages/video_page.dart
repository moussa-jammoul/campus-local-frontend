// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussa-jammoul/campus-local-frontend)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.
// ignore_for_file: avoid_print

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/courses/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/errorpage/error_page.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/loadingpage/loadingpage.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/video_page_vm.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/favorite_filter.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/imageAppbar.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/video_app_bar.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/VideoService/media_video_service.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/media_services.dart';
import 'package:flutterfrontenduniprojectmanager/router/routes_data.dart';
import 'package:go_router/go_router.dart';

class VideoPage extends ConsumerStatefulWidget {
  const VideoPage({super.key, required this.courseUuid});
  final String courseUuid;

  @override
  ConsumerState<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends ConsumerState<VideoPage> {
  final _scrollController = ScrollController();
  AsyncValue<Course?> _course = const AsyncLoading();
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load();
  }

  @override
  void didUpdateWidget(VideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.courseUuid != widget.courseUuid) _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _load() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      setState(() {
        _course = const AsyncLoading();
        _hasMore = true;
      });

      final vm = ref.read(videoPageVmProvider.notifier);
      final result =
          await AsyncValue.guard(() => vm.loadCourse(widget.courseUuid));
      if (!mounted) return;

      if (result.hasError) {
        vm.logger.e('loadCourse failed',
            error: result.error, stackTrace: result.stackTrace);
      }
      setState(() => _course = result);

      if (result.value != null) await vm.loadVideos(widget.courseUuid);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 100) _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _course.value == null) return;
    _loadingMore = true;
    try {
      final gotMore = await ref
          .read(videoPageVmProvider.notifier)
          .loadMore(widget.courseUuid);
      if (!mounted) return;
      if (!gotMore) _hasMore = false;
    } finally {
      _loadingMore = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) ref.read(videoPageVmProvider.notifier).resetOnExit();
      },
      child: _course.when(
        loading: () => const AppLoadingPage(message: 'Loading videos...'),
        error: (e, _) => AppErrorPage(onRetry: _load),
        data: (course) {
          if (course == null) {
            return const AppErrorPage(
              title: 'Course not found',
              message: 'It may have been deleted or hasn\'t synced yet.',
            );
          }
          return Scaffold(
            backgroundColor: scheme.surface,
            body: CustomScrollView(
              controller: _scrollController,
              slivers: [
                VideoAppBar(courseDetails: course),
                _VideoGridBody(course: course),
              ],
            ),
          );
        },
      ),
    );
  }
}


class _VideoGridBody extends ConsumerWidget {
  const _VideoGridBody({required this.course});
  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaList = ref.watch(mediaProvider);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (mediaList == null) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }

    if (mediaList.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.videocam_off_outlined, size: 48, color: scheme.outline),
              const SizedBox(height: 12),
              Text(
                'No videos yet',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the + button to add a video to this course.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 140,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.8, // taller than wide: thumbnail on top + name bar below
        ),
        itemCount: mediaList.length,
        itemBuilder: (context, index) {
          final media = mediaList[index];
          return VideoTile(mediaItem: media, course: course, key: ValueKey(media.uuid ?? media.id));
        },
      ),
    );
  }
}

class VideoTile extends ConsumerStatefulWidget {
   const VideoTile({super.key, required this.mediaItem, required this.course});
  final MediaForm mediaItem;
  final Course course;

  @override
  ConsumerState<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends ConsumerState<VideoTile> {
  late final MediaVideoService _service;

  Uint8List? byte;

  String? explicitPath;

  @override
  void initState() {
    super.initState();
    _service = ref.read(mediaVideopServiceProvider.notifier);
    Future.microtask(() async{
       await _load();
    });
   
  }

  @override
  void didUpdateWidget(VideoTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaItem.uuid != widget.mediaItem.uuid) {
      if (oldWidget.mediaItem.uuid != null) {
        _service.markInvisibleVIDEOthumbnail(oldWidget.mediaItem.uuid!);
      }
      byte = null;
      Future.microtask(() async{
       await _load();
    });
    }
  }

  Future<void> _load() async {
  final uuid = widget.mediaItem.uuid;
  if (uuid == null) return;

  final result = await _service.returnVIDEOthumbnail(uuid);
  if (!mounted || widget.mediaItem.uuid != uuid) return;
  setState(() => byte = result);
}
  @override
  void dispose() {
    final uuid = widget.mediaItem.uuid;
    if (uuid != null) _service.markInvisibleVIDEOthumbnail(uuid);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final media = widget.mediaItem;

    return Container(
     
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: GestureDetector(
        onTap: () {
  context.push(
    '/home/semester/${widget.course.semesterUuid}/courses/${widget.mediaItem.courseUuid}/videos/video/${widget.mediaItem.uuid}',
  );
},
        child: Column(
          children: [
           
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  byte == null
                      ? Center(
                          child: Icon(
                            Icons.movie_rounded,
                            size: 32,
                            color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                        )
                      : Image.memory(
                          byte!,
                          fit: BoxFit.cover,
                          cacheWidth: 300,
                          gaplessPlayback: true,
                        ),
                  Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 44,
                      color: Colors.white.withValues(alpha: 0.8),
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black54),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          
            Container(
              width: double.infinity,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh.withValues(alpha: 0.9),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              child: Text(
                '${media.filename}.${media.filetype}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}