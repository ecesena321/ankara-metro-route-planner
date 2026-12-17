
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'profile/traveler.dart';
import 'profile/browser_stub.dart'
    if (dart.library.js_interop) 'profile/browser_web.dart' as browser;

import 'screens/home_page.dart';
import 'screens/map_page.dart';
import 'screens/profile_page.dart';
import 'screens/reports_page.dart';

import 'widgets/viewport_stub.dart'
    if (dart.library.js_interop) 'widgets/viewport_web.dart';
import 'widgets/tab_fallback.dart'
    if (dart.library.js_interop) 'widgets/tab_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MetroApp());
}

class MetroApp extends StatelessWidget {
  final bool disableAnimations;

  const MetroApp({super.key, this.disableAnimations = false});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => Traveler()..restoreSession(),
        child: _App(disableAnimations: disableAnimations),
      );
}

class _App extends StatelessWidget {
  final bool disableAnimations;

  const _App({required this.disableAnimations});

  @override
  Widget build(BuildContext context) {
    final dark = context.select<Traveler, bool>((p) => p.dark);
    browser.setPageTheme(dark);

    final colors = ColorScheme.fromSeed(
      seedColor: dark ? const Color(0xff777777) : const Color(0xff145bd4),
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: dark ? const Color(0xff78a5ff) : const Color(0xff2859c5),
      onPrimary: dark ? const Color(0xff121212) : Colors.white,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest:
          dark ? const Color(0xff121212) : Colors.white,
      surfaceContainerLow:
          dark ? const Color(0xff2d2d2d) : const Color(0xfff2f4f8),
      surfaceContainer: dark ? const Color(0xff252525) : Colors.white,
      surfaceContainerHigh:
          dark ? const Color(0xff303030) : const Color(0xffedf0f5),
      surfaceContainerHighest:
          dark ? const Color(0xff363636) : const Color(0xffe6eaf1),
      outline: dark ? const Color(0xff777777) : const Color(0xff929baa),
      outlineVariant:
          dark ? const Color(0xff414141) : const Color(0xffdce1e9),
      surface: dark ? const Color(0xff252525) : Colors.white,
      onSurface: dark ? const Color(0xffeeeeee) : const Color(0xff122442),
      onSurfaceVariant:
          dark ? const Color(0xffbdbdbd) : const Color(0xff586b85),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Metro Asistanı',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
        fontFamilyFallback: const ["Arial", "sans-serif"],
        cardTheme: CardThemeData(
          color: colors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 1,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.surface,
            foregroundColor: colors.primary,
            elevation: 1,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.outlineVariant),
            ),
          ),
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        listTileTheme: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        colorScheme: colors,
        scaffoldBackgroundColor:
            dark ? const Color(0xff121212) : const Color(0xfff2f4f8),
        appBarTheme: AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
      builder: (context, child) => MetroViewport(
        child: disableAnimations
            ? MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: true),
                child: child ?? const SizedBox.shrink(),
              )
            : child ?? const SizedBox.shrink(),
      ),
      home: const NavigationPage(),
    );
  }
}

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int index = 0;
  bool compact = false;
  String? origin;

  void select(int next) {
    if (index == next) return;

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      index = next;
      compact = false;
    });
  }

  void plan([String? from]) {
    setState(() {
      origin = from;
      index = 0;
      compact = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final en = context.select<Traveler, bool>((p) => p.english);
    final visible = ModalRoute.isCurrentOf(context) ?? true;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          NotificationListener<UserScrollNotification>(
            onNotification: (n) {
              if (n.depth != 0 || n.metrics.axis != Axis.vertical) {
                return false;
              }

              final next = n.direction == ScrollDirection.reverse
                  ? true
                  : n.direction == ScrollDirection.forward
                      ? false
                      : compact;

              if (next != compact) {
                final currentTab = index;

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && index == currentTab && next != compact) {
                    setState(() => compact = next);
                  }
                });
              }

              return false;
            },
            child: switch (index) {
              0 => HomePage(
                  onReports: () => select(2),
                  initialStation: origin,
                  onOriginChanged: (id) => origin = id,
                ),
              1 => const MapPage(),
              2 => const ReportsPage(),
              _ => ProfilePage(onPlan: plan),
            },
          ),
          if (!keyboardOpen && visible)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 424),
                    child: LayoutBuilder(
                      builder: (context, constraints) => AnimatedContainer(
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        width: constraints.maxWidth * (compact ? .82 : 1.0),
                        height: compact ? 64 : 84,
                        child: MetroTabs(
                          index: index,
                          english: en,
                          compact: compact,
                          onChanged: select,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
