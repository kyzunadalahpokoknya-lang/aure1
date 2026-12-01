import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:page_transition/page_transition.dart';
import 'package:toastification/toastification.dart';

import 'screens/home.dart';
import 'screens/library.dart';
import 'screens/search.dart';
import 'services/jiosaavn.dart';
import 'services/systemconfig.dart';
import 'services/audiohandler.dart';
import 'services/localnotification.dart';
import 'shared/constants.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.init();
  packageInfo = await PackageInfo.fromPlatform();

  await initNotifications();
  await SystemUiConfigurator.configure();

  runApp(ToastificationWrapper(child: ProviderScope(child: const MyApp())));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    // Deep links
    _linkSubscription = AppLinks().uriLinkStream.listen((uri) {
      debugPrint('onAppLink: $uri');
    });
    // Await the audioHandler FutureProvider
    await ref.read(audioHandlerProvider.future);
    await saavn.initBaseUrl();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(audioHandlerProvider);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeNotifier,
      builder: (context, mode, _) {
        return DynamicColorBuilder(
          builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
            // AURÉ Pure White Liquid Glass
            final ColorScheme lightScheme = ColorScheme.fromSeed(
              seedColor: const Color(0xFF2C3E50),
              brightness: Brightness.light,
              primary: const Color(0xFF2C3E50),
              surface: const Color(0xFFF5F7FA),
              onSurface: const Color(0xFF1A1D21),
            );
            final ColorScheme darkScheme = ColorScheme.fromSeed(
              seedColor: const Color(0xFF2C3E50),
              brightness: Brightness.dark,
            );

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                colorScheme: lightScheme,
                useMaterial3: true,
                fontFamily: 'SpotifyMix',
                textTheme: ThemeController().spotifyTextTheme.apply(
                  bodyColor: const Color(0xFF1A1D21),
                  displayColor: const Color(0xFF1A1D21),
                ),
                scaffoldBackgroundColor: const Color(0xFFF5F7FA),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  foregroundColor: Color(0xFF1A1D21),
                ),
              ),
              darkTheme: ThemeData(
                colorScheme: darkScheme,
                useMaterial3: true,
                fontFamily: 'SpotifyMix',
                textTheme: ThemeController().spotifyTextTheme,
              ),
              themeMode: ThemeMode.light, // Force pure white glass look
              onGenerateRoute: (settings) {
                Widget page;
                switch (settings.name) {
                  case '/search':
                    page = const Search();
                    break;
                  case '/library':
                    page = const LibraryPage();
                    break;
                  default:
                    page = const Home();
                }
                return PageTransition(
                  type: PageTransitionType.rightToLeft,
                  child: page,
                  settings: settings,
                  duration: const Duration(milliseconds: 300),
                  reverseDuration: const Duration(milliseconds: 300),
                );
              },
            );
          },
        );
      },
    );
  }
}
