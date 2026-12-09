import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/DataServices/writing_courses.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/courses/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/log/logger_provider.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/favorite_filter.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/media_services.dart';
import 'package:logger/logger.dart';

class ImagePageVm extends Notifier<void> {
  late Logger logger;

  @override
  void build() {
    logger = ref.read(loggerProvider);
  }

  /// Returns the course, or null if it doesn't exist. Throws on failure.
  Future<Course?> loadCourse(String courseUuid) {
    return ref.read(writeCourseProvider.notifier).findByUuid(courseUuid);
  }

  Future<void> loadImages(String courseUuid) {
    return ref
        .read(mediaServiceProvider.notifier)
        .readData(courseUuid, mediaImageFormats);
  }

  /// Loads the next batch. Returns true if new items arrived.
  Future<bool> loadMore(String courseUuid) async {
    final before = ref.read(mediaProvider)?.length ?? 0;
    await loadImages(courseUuid);
    final after = ref.read(mediaProvider)?.length ?? 0;
    return after > before;
  }

  void resetOnExit() {
    ref.read(mediaProvider.notifier).resetMediaState();
    ref.read(currentFavStateProvider.notifier).resetToFalse();
  }
}

final imagePageVmProvider = NotifierProvider<ImagePageVm, void>(ImagePageVm.new);