import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_shell.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/profile_settings/component_gallery_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HumoEnglishApp()));
}

class HumoEnglishApp extends StatefulWidget {
  const HumoEnglishApp({super.key});

  @override
  State<HumoEnglishApp> createState() => _HumoEnglishAppState();
}

class _HumoEnglishAppState extends State<HumoEnglishApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('uz');
  bool _reduceEffects = false;
  bool _reduceMotion = false;
  bool _kidsSkin = false;
  bool _onboarded = false;

  late final GoRouter _router = GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      if (_onboarded && state.matchedLocation == '/onboarding') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(
          onLanguageChanged: (code) => setState(() => _locale = Locale(code)),
          onCompleted: ({
            required languageCode,
            required targetBand,
            required placementBand,
          }) {
            setState(() {
              _locale = Locale(languageCode);
              _onboarded = true;
            });
            context.go('/home');
          },
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => HomeShell(
          themeMode: _themeMode,
          onThemeModeChanged: (m) => setState(() => _themeMode = m),
          reduceEffects: _reduceEffects,
          onReduceEffectsChanged: (v) => setState(() => _reduceEffects = v),
          reduceMotion: _reduceMotion,
          onReduceMotionChanged: (v) => setState(() => _reduceMotion = v),
          kidsSkin: _kidsSkin,
          onKidsSkinChanged: (v) => setState(() => _kidsSkin = v),
        ),
      ),
      GoRoute(
        path: '/debug/gallery',
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Humo English',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: _locale,
      supportedLocales: const [Locale('uz'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
