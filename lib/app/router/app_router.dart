import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/post_model.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/profile_setup_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/challenges/presentation/crew_detail_screen.dart';
import '../../features/challenges/presentation/today_challenges_screen.dart';
import '../../features/home/presentation/screens/crew_settings_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/photo/presentation/camera_screen.dart';
import '../../features/photo/presentation/preview_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/showcase/presentation/neon_showcase_screen.dart';
import '../../features/timeline/presentation/calendar_timeline_screen.dart';
import '../../features/timeline/presentation/day_challenges_screen.dart';
import '../../features/timeline/presentation/submission_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      if (authState.status == AuthStatus.initial || authState.status == AuthStatus.loading) {
        return null;
      }

      final isAuth = authState.isAuthenticated;
      final isPublicShowcase = state.matchedLocation == '/neon-showcase';
      final isAuthRoute = state.matchedLocation == '/welcome' || state.matchedLocation == '/auth';

      if (isPublicShowcase) {
        return null;
      }

      if (!isAuth && !isAuthRoute) {
        return '/welcome';
      }

      if (isAuth && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/neon-showcase',
        builder: (context, state) => const NeonShowcaseScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) {
          final mode = state.uri.queryParameters['mode'];
          final isSignUp = mode == 'signup';
          return AuthScreen(isSignUpInitial: isSignUp);
        },
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/crews/:groupId',
        builder: (context, state) {
          final groupId = state.pathParameters['groupId']!;
          return CrewDetailScreen(groupId: groupId);
        },
      ),
      GoRoute(
        path: '/crews/:groupId/settings',
        builder: (context, state) {
          final groupId = state.pathParameters['groupId']!;
          return CrewSettingsScreen(groupId: groupId);
        },
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) {
          final groupId = state.uri.queryParameters['groupId'] ?? '';
          final challengeId = state.uri.queryParameters['challengeId'] ?? '';
          final isReplace = state.uri.queryParameters['isReplace'] == 'true';
          return CameraScreen(
            groupId: groupId,
            challengeId: challengeId,
            isReplace: isReplace,
          );
        },
      ),
      GoRoute(
        path: '/preview',
        builder: (context, state) {
          final groupId = state.uri.queryParameters['groupId'] ?? '';
          final challengeId = state.uri.queryParameters['challengeId'] ?? '';
          final isReplace = state.uri.queryParameters['isReplace'] == 'true';
          Uint8List bytes = Uint8List(0);
          String fileName = 'photo.jpg';
          File? file;

          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            bytes = map['bytes'] as Uint8List? ?? Uint8List(0);
            fileName = map['name']?.toString() ?? 'photo.jpg';
          } else if (state.extra is Uint8List) {
            bytes = state.extra as Uint8List;
          } else if (state.extra is File) {
            file = state.extra as File;
          }

          return PreviewScreen(
            bytes: bytes,
            fileName: fileName,
            file: file,
            groupId: groupId,
            challengeId: challengeId,
            isReplaceInitial: isReplace,
          );
        },
      ),
      GoRoute(
        path: '/submission/:postId',
        builder: (context, state) {
          final post = state.extra as PostModel;
          return SubmissionDetailScreen(post: post);
        },
      ),
      GoRoute(
        path: '/timeline/day',
        builder: (context, state) {
          final groupId = state.uri.queryParameters['groupId'] ?? '';
          final date = state.uri.queryParameters['date'] ?? '';
          return DayChallengesScreen(groupId: groupId, date: date);
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          int index = 0;
          final location = state.matchedLocation;
          if (location.startsWith('/timeline')) {
            index = 1;
          } else if (location.startsWith('/crews')) {
            index = 2;
          } else if (location.startsWith('/profile')) {
            index = 3;
          }
          return MainShell(currentIndex: index, child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const TodayChallengesScreen(),
          ),
          GoRoute(
            path: '/challenges',
            builder: (context, state) => const TodayChallengesScreen(),
          ),
          GoRoute(
            path: '/timeline',
            builder: (context, state) => const CalendarTimelineScreen(),
          ),
          GoRoute(
            path: '/crews',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
