import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/watch_auth_state.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _activateAppCheck();
  await initDependencies();

  final router = AppRouter.create(
    isSignedIn: () => sl<AuthRepository>().currentUser != null,
    authChanges: sl<WatchAuthState>()(),
  );
  runApp(App(router: router));
}

/// App Check protects the Firebase AI Logic calls (README, App Check section).
/// Debug builds use the debug provider: register the token printed in the
/// logs under Firebase console > App Check > Manage debug tokens.
/// On the web, pass `--dart-define=RECAPTCHA_SITE_KEY=<reCAPTCHA v3 key>`;
/// without it App Check stays off on the web.
Future<void> _activateAppCheck() async {
  const webKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');
  if (kIsWeb && webKey.isEmpty) return;
  await FirebaseAppCheck.instance.activate(
    providerWeb: kIsWeb ? ReCaptchaV3Provider(webKey) : null,
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );
}
