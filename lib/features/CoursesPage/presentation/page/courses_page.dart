import 'dart:async';
// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussa-jammoul/campus-local-frontend)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/courses/courses_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/semester/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/errorpage/error_page.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/loadingpage/loadingpage.dart';
import 'package:flutterfrontenduniprojectmanager/features/CoursesPage/presentation/page/courses_page_vm.dart';
import 'package:flutterfrontenduniprojectmanager/features/CoursesPage/presentation/widgets/app_bar_glacier.dart';
import 'package:flutterfrontenduniprojectmanager/features/CoursesPage/presentation/widgets/courses_home.dart';


class CoursesPage extends ConsumerStatefulWidget {
  const CoursesPage({super.key, required this.semesterUuid});
  final String semesterUuid;

  @override
  ConsumerState<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends ConsumerState<CoursesPage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(CoursesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.semesterUuid != widget.semesterUuid) _loadData();
  }

  void _loadData() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final vm = ref.read(coursesPageVMProvider(widget.semesterUuid).notifier);
    vm.loadSemester();
    vm.readLocalCourses();
  });
}

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semesterAsync =
        ref.watch(coursesPageVMProvider(widget.semesterUuid));

    return semesterAsync.when(
      loading: () => AppLoadingPage(),
     
      error: (e, _) => AppErrorPage(showBackButton: true,),
      data: (semester) {
        if (semester == null) {
          return AppErrorPage(showBackButton: true,);
        }
        return Scaffold(
          backgroundColor: scheme.surface,
          body: CustomScrollView(
            slivers: [
              CourseAppBarGlacier(semesterName: semester.semesterName),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [CoursesHome(semester: semester)],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}