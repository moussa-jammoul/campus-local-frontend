// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussajammoul/campuslocal)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutterfrontenduniprojectmanager/router/router_animation_transition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/DataServices/writing_courses.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/DataServices/writing_media.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/courses/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/semester/form.dart';
import 'package:flutterfrontenduniprojectmanager/features/CoursesPage/presentation/page/courses_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/all_media_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/detailed_image.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/file_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/image_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/video_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/pages/video_player_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/UserAdditionalDataRequirementPage/presentation/page/page.dart';
import 'package:flutterfrontenduniprojectmanager/features/homepage/presentation/page/home_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/homepage/presentation/page/settings_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/loginpage/presentation/page/login_page.dart';
import 'package:flutterfrontenduniprojectmanager/features/waitingToverifyEmailPage/presentation/page/waiting_to_verfiy_email_page.dart';
import 'package:flutterfrontenduniprojectmanager/router/refresh_listen_able.dart';
import 'package:flutterfrontenduniprojectmanager/router/router_redirect_logique.dart';
import 'package:flutterfrontenduniprojectmanager/router/routes_data.dart';
import 'package:go_router/go_router.dart';

String? getCurrentLocation({Ref? ref, WidgetRef? widgetRef}) {
  final router = ref != null
      ? ref.read(routerProvider)
      : widgetRef?.read(routerProvider);
  if (router == null) return null;

  final config = router.routerDelegate.currentConfiguration;
  final lastMatch = config.last;
  final matchList = lastMatch is ImperativeRouteMatch ? lastMatch.matches : config;
  return matchList.uri.toString();
}

final navigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref){

 final routerNotifier = RefreshListenAbleRouterNotifier(ref);

 return GoRouter(
  
    navigatorKey: navigatorKey,
    refreshListenable:routerNotifier ,
    
    initialLocation: '/home',
    redirect: (context, state) {
      
      String? redirectResult = ref.read(routerRedirectLogiqueProvider.notifier).authRedirect(state);
      if (redirectResult != null){
        return redirectResult;
      }
      
      //checking if email verified
      redirectResult = ref.read(routerRedirectLogiqueProvider.notifier).emailVerificationRedirect(state);
      if(redirectResult != null){
        return redirectResult;
      }
      
      return null;
},
    routes: [
  GoRoute(
    path: '/login',
    pageBuilder: (context, state) =>
        fadePage(state: state, child: LoginPage()),
  ),
  GoRoute(
    path: '/waitingToVerify',
    pageBuilder: (context, state) =>
        fadePage(state: state, child: WaitingToVerfiyEmailPage()),
  ),
  GoRoute(
    path: '/home',
    pageBuilder: (context, state) =>
        fadePage(state: state, child: HomePage()),
    routes: [
      GoRoute(
        path: 'allmedia',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: AllMediaPage()),
        routes: [
          GoRoute(
            path: 'detailedimage/:uuid',
            pageBuilder: (context, state) => slideUpPage(
              state: state,
              child: DetailedImage(imageUuid: state.pathParameters['uuid']!),
            ),
          ),
          GoRoute(
            path: 'detailedvideo/:uuid',
            pageBuilder: (context, state) => slideUpPage(
              state: state,
              child: VideoDetailLoader(videoUuid: state.pathParameters['uuid']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: 'settings',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: SettingsPage()),
      ),
      GoRoute(
        path: 'semester/:semesteruuid',
        pageBuilder: (context, state) => slidePage(
          state: state,
          child: CoursesPage(semesterUuid: state.pathParameters['semesteruuid']!),
        ),
        routes: [
          GoRoute(
            path: 'courses/:courseuuid/images',
            pageBuilder: (context, state) => slidePage(
              state: state,
              child: ImagePage(courseUuid: state.pathParameters['courseuuid']!),
            ),
            routes: [
              GoRoute(
                path: 'image/:uuid',
                pageBuilder: (context, state) => slideUpPage(
                  state: state,
                  child: DetailedImage(imageUuid: state.pathParameters['uuid']!),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'courses/:courseuuid/files',
            pageBuilder: (context, state) => slidePage(
              state: state,
              child: FilePage(courseUuid: state.pathParameters['courseuuid']!),
            ),
          ),
          GoRoute(
            path: 'courses/:courseuuid/videos',
            pageBuilder: (context, state) => slidePage(
              state: state,
              child: VideoPage(courseUuid: state.pathParameters['courseuuid']!),
            ),
            routes: [
              GoRoute(
                path: 'video/:uuid',
                pageBuilder: (context, state) => slideUpPage(
                  state: state,
                  child: VideoDetailLoader(videoUuid: state.pathParameters['uuid']!),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: '/AdditionalDataSheet',
    pageBuilder: (context, state) =>
        fadePage(state: state, child: UserAdditionalDataRequirementPage()),
  ),
],
  );

});


