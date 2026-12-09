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
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/image_page_vm.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/favorite_filter.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/imageAppbar.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/ImageService/media_image_service.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/media_services.dart';
import 'package:flutterfrontenduniprojectmanager/router/routes_data.dart';
import 'package:go_router/go_router.dart';

class ImagePage extends ConsumerStatefulWidget {
  const ImagePage({super.key, required this.courseUuid});
  final String courseUuid;

  @override
  ConsumerState<ImagePage> createState() => _ImagePageState();
}

class _ImagePageState extends ConsumerState<ImagePage> {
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
  void didUpdateWidget(ImagePage oldWidget) {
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

      final vm = ref.read(imagePageVmProvider.notifier);
      final result =
          await AsyncValue.guard(() => vm.loadCourse(widget.courseUuid));
      if (!mounted) return;

      if (result.hasError) {
        vm.logger.e('loadCourse failed',
            error: result.error, stackTrace: result.stackTrace);
      }
      setState(() => _course = result);

      if (result.value != null) {
        await vm.loadImages(widget.courseUuid);
      }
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
          .read(imagePageVmProvider.notifier)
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
        if (didPop) ref.read(imagePageVmProvider.notifier).resetOnExit();
      },
      child: _course.when(
        loading: () => const AppLoadingPage(message: 'Loading images...'),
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
                ImageAppBar(courseDetails: course),
                _ImageGridBody(course: course,),
              ],
            ),
          );
        },
      ),
    );
  }
}


class _ImageGridBody extends ConsumerWidget {
  final Course course;
  const _ImageGridBody({required this.course});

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
              Icon(Icons.image_not_supported_outlined,
                  size: 48, color: scheme.outline),
              const SizedBox(height: 12),
              Text(
                'No images yet',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the + button to add media to this course.',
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
          childAspectRatio: 1, 
          mainAxisExtent: 140
        ),
        itemCount: mediaList.length,
        
        itemBuilder: (context, index) {
          final media = mediaList[index];
          return ImageTile(mediaItem: media ,  key: ValueKey(media.id),course:course , );
        },
      ),
    );
  }
}

class ImageTile extends ConsumerStatefulWidget {
  const ImageTile({super.key, required this.mediaItem , required this.course});

  final MediaForm mediaItem;
  final Course course;

  @override
  ConsumerState<ImageTile> createState() => _ImageTileState();
}

class _ImageTileState extends ConsumerState<ImageTile> {
  late final MediaImageService _service;

  Uint8List? byte;
  
  @override
  void initState() {
    super.initState();
    _service = ref.read(mediaImageServiceProvider.notifier); 
    _load();
  }


  @override
  void didUpdateWidget(ImageTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaItem.id != widget.mediaItem.id) {
      if (oldWidget.mediaItem.id != null) {
        _service.markInvisibleImage(oldWidget.mediaItem.id!);
      }
      byte = null;
      _load();
    }
  }

  Future<void> _load() async {
    final id = widget.mediaItem.id;
    if (id == null) return;

    final result = await _service.returnMediaImage(id);

  
    if (!mounted || widget.mediaItem.id != id) return;
    setState(() => byte = result);
  }

  @override
  void dispose() {
    final id = widget.mediaItem.id;
    if (id != null) _service.markInvisibleImage(id);
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  final bool mediaExistLocally = widget.mediaItem.mediaExistLocally ?? true; //null not possible , because always the data base init it , and we re-read the inserted data , so we will consider it as true if somehow it read the state directly

  return GestureDetector(
    onTap: () {
      context.push('/home/semester/${widget.course.semesterUuid}/courses/${widget.mediaItem.courseUuid}/images/image/${widget.mediaItem.uuid}', 
      );
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias, 
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: byte == null || !mediaExistLocally
                ? Center(
                    child: Icon(
                      Icons.image_rounded,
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
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.mediaItem.filename,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}
}