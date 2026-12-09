// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussa-jammoul/campus-local-frontend)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/errorpage/error_page.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/loadingpage/loadingpage.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/media_detail_sheet.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/video_player_box.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/VideoService/media_video_service.dart';

const double ktoolbarheightAppbar = 40;

class VideoDetailLoader extends ConsumerStatefulWidget {
  const VideoDetailLoader({super.key, required this.videoUuid});
  final String videoUuid;

  @override
  ConsumerState<VideoDetailLoader> createState() => _VideoDetailLoaderState();
}

class _VideoDetailLoaderState extends ConsumerState<VideoDetailLoader> {
  Future<String?>? _pathFuture;

  @override
  void initState() {
    super.initState();
    final media = ref
        .read(mediaProvider)
        ?.firstWhereOrNull((m) => m.uuid == widget.videoUuid);
    if (media != null) {
      _pathFuture = ref
          .read(mediaVideopServiceProvider.notifier)
          .returnVideoExplicitePath(media.filepath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = ref
        .watch(mediaProvider)
        ?.firstWhereOrNull((m) => m.uuid == widget.videoUuid);

    if (media == null || _pathFuture == null) {
      return const AppErrorPage(
        title: 'Video not found',
        message: 'It may have been deleted or is no longer loaded.',
      );
    }

    return FutureBuilder<String?>(
      future: _pathFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const AppLoadingPage(message: 'Loading video...');
        }
        if (snapshot.hasError) return const AppErrorPage();
        return VideoPlayerPage(videoPath: snapshot.data, videoDetail: media);
      },
    );
  }
}



class VideoPlayerPage extends ConsumerWidget {
  const VideoPlayerPage({
    super.key,
    required this.videoPath,
    required this.videoDetail,
    
  });

  final MediaForm videoDetail;
  final String? videoPath; 
 

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final bool mediaExistLocally = videoDetail.mediaExistLocally ?? true; //null not possible , because always the data base init it , and we re-read the inserted data , so we will consider it as true if somehow it read the state directly

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: ktoolbarheightAppbar,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            onPressed: () {
              ///reading the last state of a media , because the passed videoDetail could hold
              ///ghost data if the user updated the media and didn't exit the video , so he
              ///will never see that the update really did anything , instead we rely here on always
              ///reading the new media
              final live = ref
                      .read(mediaProvider)
                      ?.firstWhereOrNull((m) => m.uuid == videoDetail.uuid) ??
                  videoDetail;
              MediaDetailSheet.show(context: context, media: live , thumbnail: videoPath);
            },
            icon: const Icon(Icons.menu),
          ),
        ],
      ),
      body: videoPath == null || !mediaExistLocally
          ? Center(child: _brokenVideo(scheme))
          : RepaintBoundary(
              
              child: SizedBox.expand(
               
                child: ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: Center(    
                    child: VideoPlayerBox(path:videoPath!)
                  ),
                ),
              ),
            ),
    );
  }

  Widget _brokenVideo(ColorScheme scheme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.videocam_off_outlined, size: 64, color: scheme.outline),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            'Video could not be loaded or it does not exist in the current device , please make sure to run "Fetch Unavailable Media" inside the setting to get any missing media',
            style: TextStyle(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

