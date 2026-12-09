import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:liquid_glass_bottom_navbar_plus/liquid_glass_bottom_navbar_plus.dart';
import 'pages/home_pages.dart';
import 'pages/login_page.dart';
import 'pages/music_pages.dart';
import 'pages/playlist_page.dart';
import 'pages/profile_page.dart';
import 'pages/taste_picker_page.dart';
import 'models/auth_manager.dart';
import 'models/like_manager.dart';
import 'models/player_manager.dart';
import 'models/playlist_manager.dart';
import 'widget/mini_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class ThemeManager extends ChangeNotifier {
  bool _isDark = false;
  bool get isDark => _isDark;

  ThemeData get currentTheme => _isDark ? ThemeData.dark() : ThemeData.light();

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthManager()),
        ChangeNotifierProvider(create: (_) => LikeManager()),
        ChangeNotifierProvider(create: (_) => PlaylistManager()),
        ChangeNotifierProvider(create: (_) => PlayerManager()),
        ChangeNotifierProvider(create: (_) => ThemeManager()),
      ],
      child: Consumer2<ThemeManager, AuthManager>(
        builder: (context, themeManager, auth, _) {
          const figmaTeal = Color(0xFF4B8E96);
          const figmaDark = Color(0xFF112022);
          const figmaBg = Color(0xFFEEF2F2);

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: themeManager.currentTheme.copyWith(
              scaffoldBackgroundColor:
                  themeManager.isDark ? const Color(0xFF121212) : figmaBg,
              primaryColor: figmaTeal,
              colorScheme: themeManager.currentTheme.colorScheme.copyWith(
                primary: figmaTeal,
                surface: themeManager.isDark
                    ? const Color(0xFF1E1E1E)
                    : Colors.white,
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              appBarTheme: AppBarTheme(
                elevation: 0,
                backgroundColor:
                    themeManager.isDark ? const Color(0xFF121212) : figmaBg,
                iconTheme: IconThemeData(
                    color: themeManager.isDark ? Colors.white : figmaDark),
                titleTextStyle: TextStyle(
                    color: themeManager.isDark ? Colors.white : figmaDark,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
            builder: (context, child) {
              return Stack(
                children: [
                  const _BackgroundPlayerHost(),
                  if (child != null) child,
                ],
              );
            },
            home: !auth.isAuthenticated
                ? const LoginPage()
                : auth.needsTasteSetup
                    ? const TastePickerPage(isOnboarding: true)
                    : const MainShell(),
          );
        },
      ),
    );
  }
}

class _BackgroundPlayerHost extends StatelessWidget {
  const _BackgroundPlayerHost();

  @override
  Widget build(BuildContext context) {
    final controller =
        context.select<PlayerManager, WebViewController?>((p) => p.webView);
    if (controller == null) return const SizedBox.shrink();
    return Positioned(
      left: 0,
      top: 0,
      width: 1,
      height: 1,
      child: IgnorePointer(
        child: WebViewWidget(controller: controller),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomePage(),
    MusicPage(),
    PlaylistPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          _pages[_index],
          if (_index == 0)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              right: 12,
              child: IconButton(
                iconSize: 28,
                icon: Icon(
                  themeManager.isDark
                      ? Icons.nightlight_round
                      : Icons.wb_sunny_rounded,
                  color: themeManager.isDark ? Colors.white70 : Colors.amber,
                ),
                onPressed: () => themeManager.toggleTheme(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          LiquidGlassBottomBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            height: 60.0,
            settings: LiquidGlassSettings(
              blur: 20.0,
              thickness: 8.0,
              glassColor: themeManager.isDark
                  ? const Color(0xCC1E1E1E)
                  : const Color(0xD9FFFFFF),
              outlineIntensity: 1.0,
            ),
            theme: LiquidGlassBarTheme(
              selectedIconColor: const Color(0xFF4B8E96),
              pillColor: const Color(0xFF4B8E96).withValues(
                alpha: themeManager.isDark ? 0.35 : 0.22,
              ),
              iconColor: themeManager.isDark
                  ? Colors.white60
                  : const Color(0xFF6B7280),
              selectedLabelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4B8E96),
              ),
              labelStyle: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: themeManager.isDark
                    ? Colors.white60
                    : const Color(0xFF6B7280),
              ),
            ),
            items: const [
              LiquidGlassBarItem(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_filled),
                label: 'Discover',
              ),
              LiquidGlassBarItem(
                icon: Icon(Icons.music_note_outlined),
                selectedIcon: Icon(Icons.music_note_rounded),
                label: 'Music',
              ),
              LiquidGlassBarItem(
                icon: Icon(Icons.queue_music_outlined),
                selectedIcon: Icon(Icons.queue_music_rounded),
                label: 'Playlists',
              ),
              LiquidGlassBarItem(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
