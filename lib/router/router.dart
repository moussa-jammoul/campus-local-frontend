// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussajammoul/campuslocal)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.

import 'package:firebase_auth/firebase_auth.dart';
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
  debugLogDiagnostics: true,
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
        builder: (context, state) {
          return LoginPage();
        },
      ),
      GoRoute(
        path: '/waitingToVerify',
         builder: (context, state) {
          return WaitingToVerfiyEmailPage();
        },

      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          return HomePage();
        },
        routes: [

          GoRoute(
            path: 'allmedia',
            builder: (context, state) {
              return AllMediaPage();
            },
          ),


          GoRoute(
            path: 'settings',
            builder: (context, state) {
              return SettingsPage();
            },
            ),
            GoRoute(
              path:'semester/:semesteruuid',
              builder : (context , state){
                final semesterUuid =  state.pathParameters['semesteruuid']!;
                
                return CoursesPage(semesterUuid: semesterUuid);
              },
              routes: [
                GoRoute(
                  path: 'courses/:courseuuid/images',
                  builder: (context, state) {
                    final courseUuid = state.pathParameters['courseuuid']!;
                    return ImagePage(courseUuid: courseUuid,);
                  },
                  routes: [
                    GoRoute(
                      path: 'image/:uuid',
                      builder: (context, state) {
                        
                        final data = state.extra as ImageRouteData;
                       
                        return DetailedImage(binary: data.bytes, imageDetail: data.imageDetail );
                      },

                    )
                  ]
                ),
                GoRoute(
                  path: 'courses/:courseuuid/files',
                  builder: (context, state) {
                    final course = state.extra as Course;
                    return FilePage(courseData: course);
                  },
                ),
                GoRoute(
                  path: 'courses/:courseuuid/videos',
                  builder: (context , state){
                    final course = state.extra as Course;
                    return VideoPage(courseData: course);
                  },
                  routes: [
                    GoRoute(
                      path: 'video/:uuid',
                      builder: (context, state) {
                        final data = state.extra as VideoRouteData;
                       
                        return VideoPlayerPage(videoPath: data.explicitPath, videoDetail: data.videoDetails);  
                      },
                    )
                  ]
                )

              ]
            )
        ]
      ),
      GoRoute(
        path: '/AdditionalDataSheet',
        builder: (context, state) {
          return  UserAdditionalDataRequirementPage();
        },
        )

    ],
  );

});


