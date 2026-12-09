import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/DataServices/writing_semester.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/courses/courses_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/semester/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/log/logger_provider.dart';
import 'package:logger/logger.dart';

class CoursesPageVm extends Notifier<AsyncValue<Semester?>> {
  CoursesPageVm(this.semesterUuid);
  final String semesterUuid;

  late final Logger logger;

  @override
  AsyncValue<Semester?> build() {
    logger = ref.read(loggerProvider);
    return const AsyncLoading();
  }

  
  Future<void> loadSemester() async {
    final result = await AsyncValue.guard(
      () => ref.read(writeSemesterProvider.notifier).findByUuid(semesterUuid),
    );
    if (!ref.mounted) return; 
    if (result.hasError) {
      logger.e('loadSemester failed',
          error: result.error, stackTrace: result.stackTrace);
    }
    
    state = result;
  }

  void readLocalCourses() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      logger.w('readLocalCourses: no user yet');
      return;
    }
    ref.read(courseProvider.notifier).readData(user.uid, semesterUuid);
  }
}

final coursesPageVMProvider = NotifierProvider.family<CoursesPageVm,
    AsyncValue<Semester?>, String>(CoursesPageVm.new);