import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zewail_community/Core/service/localnotificatons.dart';
import 'package:zewail_community/view/group/notifacation.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'Controller/GroupTeacher/cubit.dart';
import 'Controller/Notification/Cubit.dart';
import 'Controller/addcomment/cubit.dart';
import 'Controller/addpost/addpostCubit.dart';
import 'Controller/booksCubit/Cubit.dart';
import 'Controller/groups/Cubit/cubit.dart';
import 'Controller/posts/PostCubit.dart';
import 'Controller/profile/cubit.dart';
import 'Controller/unreadcupit/Cubit.dart';
import 'Core/Function/Api.dart';
import 'data/repo/PostsRepoImp.dart';
import 'data/repo/groupRepoimp.dart';
import 'view/Drawer/webView.dart';
import 'view/PostsAndUsers/AddPost.dart';
import 'view/PostsAndUsers/HomePage.dart';
import 'view/PostsAndUsers/PostsPage.dart';
import 'view/PostsAndUsers/comments.dart';
import 'view/PostsAndUsers/profile.dart';
import 'view/auth/Login.dart';
import 'view/auth/LoginTeacher.dart';
import 'view/auth/Register.dart';
import 'view/auth/homelogine.dart';
import 'view/group/Groups.dart';
import 'view/group/GroupsTeacher.dart';
import 'view/intro/OnBording.dart';
import 'view/schedule/AppointmentsPage.dart';
import 'view/report/StudentReportPage.dart';

SharedPreferences? prefs;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
// stream عشان HomePage يسمعه
final notificationPageStream = StreamController<void>.broadcast();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
await FirebaseMessaging.instance.subscribeToTopic('all_users');
  await initNotifications();

  prefs = await SharedPreferences.getInstance();

  // Status bar styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));

  // Determine start screen
  final String? token = prefs!.getString('token');
  final bool? isTeacher = prefs!.getBool('ist');
  Widget screen;

  if (token == null || token.isEmpty || isTeacher == null) {
    screen = const OnBording();
  } else {
    screen = const HomePage();
  }

  runApp(MyApp(screen: screen));
  await Permission.microphone.request();
}

class MyApp extends StatelessWidget {
  final Widget? screen;

  const MyApp({super.key, required this.screen});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Theme
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit()..loadTheme(),
        ),
        // Groups
        BlocProvider<groupCubit>(
          create: (_) =>
              groupCubit(groupRepoim(Apiservice(Dio())))..fetchgroups(),
        ),
        BlocProvider<groupTeacherCubit>(
          create: (_) =>
              groupTeacherCubit(groupRepoim(Apiservice(Dio())))
                ..fetchgroupsTeacher(),
        ),
        // Notifications
        BlocProvider<notificationCubit>(
          create: (_) =>
              notificationCubit(groupRepoim(Apiservice(Dio()))),
        ),
        // Posts
        BlocProvider<postCubit>(
          create: (_) =>
              postCubit(postRepoim(Apiservice(Dio()))),
        ),
        BlocProvider<addpostCubit>(
          create: (_) =>
              addpostCubit(postRepoim(Apiservice(Dio()))),
        ),
        BlocProvider<addcommentCubit>(
          create: (_) =>
              addcommentCubit(postRepoim(Apiservice(Dio()))),
        ),
        // Profile
        BlocProvider<getUserCubit>(
          create: (_) =>
              getUserCubit(postRepoim(Apiservice(Dio()))),
        ),
        // Books
        BlocProvider<booksCubit>(
          create: (_) =>
              booksCubit(postRepoim(Apiservice(Dio()))),
        ),
        // Unread
        BlocProvider<unreadCubit>(
          create: (_) =>
              unreadCubit(groupRepoim(Apiservice(Dio())))
                ..fetchUnreadnotif(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
              navigatorKey: navigatorKey,

            debugShowCheckedModeBanner: false,
            title: 'Rozewail',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: screen,
            routes: {
              'start': (_) => const OnBording(),
              'Register': (_) => Register(),
              'homelogin': (_) => const loginhome(),
              'Login': (_) => const Login(),
              'LoginTeacher': (_) => LoginTeacher(),
              'group': (_) => const Groupss(),
              'groupTeacher': (_) => const GroupssTeacher(),
              'posts': (_) => Psots(),
              'addpost': (_) => AddPost(),
              'profile': (_) => const ProfilePage(),
              'comments': (_) => comments(),
              'web': (_) => const MyWebView(),
              'notification': (_) => const NotificationPage(),
              'appointments': (_) => AppointmentsPage(
                    stId: prefs?.getInt('stid') ?? 0,
                  ),
              'report': (_) => StudentReportPage(
                    stId: prefs?.getInt('stid') ?? 0,
                  ),
            },
          );
        },
      ),
    );
  }
}
