
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

import 'screens/onboarding_screen.dart';
import 'screens/jelajah_screen.dart';
import 'screens/rencana_ai_screen.dart';
import 'screens/riwayat_screen.dart';
import 'screens/profil_screen.dart';

class GoPlanColors {
  static const primary = AppColors.ocean;
  static const background = AppColors.sky;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeController.load();

  await Supabase.initialize(
    url: 'https://ohlyuztybiofkzpncnjg.supabase.co',
    publishableKey: 'sb_publishable_z25RnExcrd0NnslKaZQRxQ_OLFlNUWy',
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const GoPlanApp(),
    ),
  );
}

class GoPlanApp extends StatelessWidget {
  const GoPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'GoPlan',
          debugShowCheckedModeBanner: false,

          locale: DevicePreview.locale(context),
          builder: DevicePreview.appBuilder,

          // LIGHT MODE
          theme: appTheme,

          // DARK MODE
          darkTheme: darkAppTheme,

          // MODE YANG SEDANG DIGUNAKAN
          themeMode: currentMode,

          home: const OnboardingScreen(),
        );
      },
    );
  }
}

// ==========================================
// MAIN NAVIGATION
// ==========================================

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const JelajahScreen(),
    const RencanaAiScreen(),
    const RiwayatScreen(),
    const ProfilScreen(),
  ];

  final List<Map<String, dynamic>> _navItems = [
    {
      'icon': Icons.explore_outlined,
      'label': 'Explore',
    },
    {
      'icon': Icons.auto_awesome_outlined,
      'label': 'AI Plan',
    },
    {
      'icon': Icons.history_rounded,
      'label': 'Riwayat',
    },
    {
      'icon': Icons.person_outline,
      'label': 'Profile',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeColor =
        isDark ? AppColors.darkOcean : AppColors.ocean;

    final inactiveColor =
        isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return Scaffold(
      body: Stack(
        children: [
          _screens[_currentIndex],

          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 18,
                    sigmaY: 18,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface.withValues(alpha: 0.92)
                          : Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.10)
                            : AppColors.softOcean.withValues(alpha: 0.8),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.10),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        _navItems.length,
                        (index) {
                          final isActive = _currentIndex == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _currentIndex = index;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              padding: EdgeInsets.symmetric(
                                horizontal: isActive ? 15 : 12,
                                vertical: 10,
                              ),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? activeColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _navItems[index]['icon'],
                                    color: isActive
                                        ? (isDark
                                            ? AppColors.darkBackground
                                            : Colors.white)
                                        : inactiveColor,
                                    size: 20,
                                  ),
                                  if (isActive) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      _navItems[index]['label'],
                                      style: TextStyle(
                                        color: isDark
                                            ? AppColors.darkBackground
                                            : Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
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
