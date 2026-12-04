import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/study_tools/presentation/pages/study_hub_page.dart';
import '../../features/subjects/presentation/pages/note_editor_page.dart';
import '../../features/subjects/presentation/pages/subject_notes_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';

/// Route paths. See docs/product/features.md (§ Screen map).
class AppRoutes {
  const AppRoutes._();

  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const subjects = '/subjects';
  static const profile = '/profile';

  static String subjectNotes(String subjectId) => '/subjects/$subjectId';
  static String newNote(String subjectId) => '/subjects/$subjectId/notes/new';
  static String note(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId';
  static String study(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId/study';
}

/// Re-runs the router `redirect` every time the auth stream emits.
class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(Stream<Object?> authChanges) {
    _subscription = authChanges.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  const AppRouter._();

  static const _publicRoutes = {
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.forgotPassword,
  };

  static GoRouter create({
    required bool Function() isSignedIn,
    required Stream<Object?> authChanges,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.subjects,
      refreshListenable: AuthRefreshListenable(authChanges),
      redirect: (context, state) {
        final signedIn = isSignedIn();
        final path = state.matchedLocation;
        final isPublic = _publicRoutes.contains(path);
        if (!signedIn && !isPublic) return AppRoutes.login;
        if (signedIn &&
            (path == AppRoutes.login || path == AppRoutes.register)) {
          return AppRoutes.subjects;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: AppRoutes.subjects,
          builder: (context, state) => const SubjectsPage(),
        ),
        GoRoute(
          path: '/subjects/:subjectId',
          builder: (context, state) =>
              SubjectNotesPage(subjectId: state.pathParameters['subjectId']!),
        ),
        // `new` must be declared before `:noteId`.
        GoRoute(
          path: '/subjects/:subjectId/notes/new',
          builder: (context, state) =>
              NoteEditorPage(subjectId: state.pathParameters['subjectId']!),
        ),
        GoRoute(
          path: '/subjects/:subjectId/notes/:noteId',
          builder: (context, state) => NoteEditorPage(
            subjectId: state.pathParameters['subjectId']!,
            noteId: state.pathParameters['noteId'],
          ),
        ),
        GoRoute(
          path: '/subjects/:subjectId/notes/:noteId/study',
          builder: (context, state) => StudyHubPage(
            subjectId: state.pathParameters['subjectId']!,
            noteId: state.pathParameters['noteId']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfilePage(),
        ),
      ],
    );
  }
}
