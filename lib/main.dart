import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/models/workshop.dart';
import 'core/services/app_session.dart';
import 'core/theme/app_theme.dart';
import 'features/app_shell.dart';
import 'features/auth/pages/interests_page.dart';
import 'features/auth/pages/login_page.dart';
import 'features/auth/pages/signup_page.dart';
import 'features/booking/booking_confirmation_page.dart';
import 'features/splash/splash_page.dart';
import 'features/workshop_details/pages/workshop_details_page.dart';
import 'firebase_options.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await AppSessionManager.instance.initializeSession();
  runApp(const ArtHubApp());
}

class ArtHubApp extends StatelessWidget {
  const ArtHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSessionManager.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'ArtHub',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const SplashPage(),
          routes: {
            AppRoutes.login: (_) => const LoginPage(),
            AppRoutes.signUp: (_) => const SignupPage(),
            AppRoutes.interests: (_) => const InterestsPage(),
            AppRoutes.home: (_) => const AppShell(),
            AppRoutes.workshops: (_) => const AppShell(initialIndex: 1),
            AppRoutes.favorites: (_) => const AppShell(initialIndex: 2),
            AppRoutes.profile: (_) => const AppShell(initialIndex: 3),
          },
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.workshopDetails) {
              final workshop = settings.arguments as Workshop?;
              if (workshop == null) {
                return MaterialPageRoute(builder: (_) => const SizedBox.shrink());
              }
              return MaterialPageRoute(
                builder: (_) => WorkshopDetailsPage(workshop: workshop),
              );
            }

            if (settings.name == AppRoutes.bookingConfirmation) {
              final workshop = settings.arguments as Workshop?;
              if (workshop == null) {
                return MaterialPageRoute(builder: (_) => const SizedBox.shrink());
              }
              return MaterialPageRoute(
                builder: (_) => BookingConfirmationPage(workshop: workshop),
              );
            }
            return null;
          },
        );
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AppSessionManager.instance;

    if (!session.isAuthenticated) {
      return const LoginPage();
    }

    if (!session.hasCompletedOnboarding) {
      return const InterestsPage();
    }

    return const AppShell();
  }
}
