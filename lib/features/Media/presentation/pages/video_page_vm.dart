

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/DataServices/writing_courses.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/courses/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/log/logger_provider.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/favorite_filter.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/media_services.dart';
import 'package:logger/logger.dart';

class VideoPageVm extends Notifier<void> {
  late Logger logger;

  @override
  void build() {
    logger = ref.read(loggerProvider);
  }

  Future<Course?> loadCourse(String courseUuid) =>
      ref.read(writeCourseProvider.notifier).findByUuid(courseUuid);

  Future<void> loadVideos(String courseUuid) => ref
      .read(mediaServiceProvider.notifier)
      .readData(courseUuid, mediaVideoFormats);

  Future<bool> loadMore(String courseUuid) async {
    final before = ref.read(mediaProvider)?.length ?? 0;
    await loadVideos(courseUuid);
    final after = ref.read(mediaProvider)?.length ?? 0;
    return after > before;
  }

  void resetOnExit() {
    ref.read(mediaProvider.notifier).resetMediaState();
    ref.read(currentFavStateProvider.notifier).resetToFalse();
  }
}

final videoPageVmProvider = NotifierProvider<VideoPageVm, void>(VideoPageVm.new);