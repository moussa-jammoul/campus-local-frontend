// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussa-jammoul/campus-local-frontend)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.
import 'dart:async';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/file_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/image_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/video_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/favorite_filter.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/media_detail_sheet.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/FileService/media_file_service.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/ImageService/media_image_service.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/VideoService/media_video_service.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/media_services.dart';

import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';







class AllMediaPage extends ConsumerStatefulWidget {
  const AllMediaPage({super.key});

  @override
  ConsumerState<AllMediaPage> createState() => _AllMediaPageState();
}

class _AllMediaPageState extends ConsumerState<AllMediaPage> {

 

  final _scrollController = ScrollController();
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    ref.read(mediaServiceProvider.notifier).readData(null,null);
  }

  @override
  void dispose() {
    _scrollController.dispose(); 
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 100) {
      _loadMore();
     
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    _loadingMore = true;
    try {
      final before = ref.read(mediaProvider)?.length ?? 0;

      await ref
          .read(mediaServiceProvider.notifier)
          .readData(null,null);

      if (!mounted) return;
      final after = ref.read(mediaProvider)?.length ?? 0;
      if (after == before) _hasMore = false;   
    } finally {
      _loadingMore = false;
    }
  }


  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
  
    final List<MediaForm>? mediaList = ref.watch(mediaProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
        FavoritesButton(),
        IconButton(
          onPressed: () {
            unawaited(
              ref
                  .read(mediaServiceProvider.notifier)
                  .fetchCloudData(),
            );
          },
          icon: const Icon(Icons.refresh),
        ),
        const SizedBox(width: 12),
      ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('All Media'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.25),
                border: Border(
                  bottom: BorderSide(
                    color: scheme.onSurface.withValues(alpha: 0.08),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body:PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop){ 
            ref.read(mediaProvider.notifier).resetMediaState();
            ref.read(currentFavStateProvider.notifier).resetToFalse();
            }
        },
        child: _buildBody(mediaList, scheme),
      )
    );
  }

  Widget _buildBody(List<MediaForm>? mediaList, ColorScheme scheme) {
    if (mediaList == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (mediaList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.perm_media_outlined,
              size: 64,
              color: scheme.onSurface.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 12),
            Text(
              'No Media yet'
              ,
              
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
       
        SliverPadding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 8,
            left: 8,
            right: 8,
            bottom: 8,
          ),
          sliver: SliverGrid(
            
            gridDelegate: const  SliverGridDelegateWithMaxCrossAxisExtent(
            
              maxCrossAxisExtent: 140,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1,
          mainAxisExtent: 140 
             
            ),
            delegate: SliverChildBuilderDelegate(
              
              
              (context, index) => decideTile(mediaList[index]),
              childCount: mediaList.length,
            ),
          ),
        ),
      ],
    );
  }


  ///this function is used to return a specific tile 
  ///depending on the type of the media
  //TODO create here it's own tile 
  Widget decideTile(MediaForm media) {
  if (mediaFileFormats.contains(media.filetype)) {
    return AllMediaFileTile(mediaItem: media, key: ValueKey(media.id));
  } else if (mediaImageFormats.contains(media.filetype)) {
    return AllMediaImageTile(mediaItem: media, key: ValueKey(media.id));
  } else {
    return AllMediaVideoTile(mediaItem: media, key: ValueKey(media.id));
  }
}
}

class AllMediaImageTile extends ConsumerStatefulWidget {
  const AllMediaImageTile({super.key, required this.mediaItem});
  final MediaForm mediaItem;

  @override
  ConsumerState<AllMediaImageTile> createState() => _AllMediaImageTileState();
}

class _AllMediaImageTileState extends ConsumerState<AllMediaImageTile> {
  late final MediaImageService _service;
  Uint8List? byte;

  @override
  void initState() {
    super.initState();
    _service = ref.read(mediaImageServiceProvider.notifier);
    _load();
  }

  @override
  void didUpdateWidget(AllMediaImageTile oldWidget) {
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
    final bool mediaExistLocally = widget.mediaItem.mediaExistLocally ?? true;

    return GestureDetector(
      onTap: () =>
          context.push('/home/allmedia/detailedimage/${widget.mediaItem.uuid}'),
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
                      child: Icon(Icons.image_rounded,
                          size: 32,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.5)),
                    )
                  : Image.memory(byte!,
                      fit: BoxFit.cover, cacheWidth: 300, gaplessPlayback: true),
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

class AllMediaVideoTile extends ConsumerStatefulWidget {
  const AllMediaVideoTile({super.key, required this.mediaItem});
  final MediaForm mediaItem;

  @override
  ConsumerState<AllMediaVideoTile> createState() => _AllMediaVideoTileState();
}

class _AllMediaVideoTileState extends ConsumerState<AllMediaVideoTile> {
  late final MediaVideoService _service;
  Uint8List? byte;

  @override
  void initState() {
    super.initState();
    _service = ref.read(mediaVideopServiceProvider.notifier);
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(AllMediaVideoTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaItem.uuid != widget.mediaItem.uuid) {
      if (oldWidget.mediaItem.uuid != null) {
        _service.markInvisibleVIDEOthumbnail(oldWidget.mediaItem.uuid!);
      }
      byte = null;
      Future.microtask(_load);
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
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: GestureDetector(
        onTap: () => context.push('/home/allmedia/detailedvideo/${media.uuid}'),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  byte == null
                      ? Center(
                          child: Icon(Icons.movie_rounded,
                              size: 32,
                              color: scheme.onSurfaceVariant
                                  .withValues(alpha: 0.5)))
                      : Image.memory(byte!,
                          fit: BoxFit.cover,
                          cacheWidth: 300,
                          gaplessPlayback: true),
                  Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 44,
                      color: Colors.white.withValues(alpha: 0.8),
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black54)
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
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(16)),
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

class AllMediaFileTile extends ConsumerWidget {
  const AllMediaFileTile({super.key, required this.mediaItem});
  final MediaForm mediaItem;

  IconData _iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'doc':
      case 'docx':
        return Icons.description_rounded;
      case 'xls':
      case 'xlsx':
      case 'csv':
        return Icons.table_chart_rounded;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_rounded;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.folder_zip_rounded;
      case 'txt':
        return Icons.article_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Future<void> _openFile(WidgetRef ref, BuildContext context) async {
    final path = await ref
        .read(mediaFileServiceProvider.notifier)
        .grabExplicitPath(mediaItem.filepath);

    if (!context.mounted) return;
    final bool mediaExistLocally = mediaItem.mediaExistLocally ?? false;

    if (path == null || !mediaExistLocally) {
      _showMessage(
        context,
        'The file does not exist locally, please make sure to run '
        '"Fetch Unavailable Media" inside the setting to get any missing media',
      );
      return;
    }

    final result = await ref
        .read(mediaFileServiceProvider.notifier)
        .openFileViaExternalApp(path);
    if (!context.mounted) return;

    if (result.type != ResultType.done) {
      final message = switch (result.type) {
        ResultType.noAppToOpen => 'No app found that can open this file',
        ResultType.fileNotFound => 'The file was not found on this device',
        ResultType.permissionDenied => 'Permission denied while opening the file',
        _ => 'Could not open the file',
      };
      _showMessage(context, message);
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: GestureDetector(
        onLongPress: () {
          final live = ref
                  .read(mediaProvider)
                  ?.firstWhereOrNull((m) => m.uuid == mediaItem.uuid) ??
              mediaItem;
          MediaDetailSheet.show(context: context, media: live);
        },
        onTap: () => unawaited(_openFile(ref, context)),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_iconFor(mediaItem.filetype),
                        size: 40,
                        color: scheme.primary.withValues(alpha: 0.8)),
                    const SizedBox(height: 4),
                    Text(
                      mediaItem.filetype.toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh.withValues(alpha: 0.9),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Text(
                '${mediaItem.filename}.${mediaItem.filetype}',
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

