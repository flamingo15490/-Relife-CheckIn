import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'providers/dimension_provider.dart';
import 'providers/task_provider.dart';
import 'providers/checkin_provider.dart';
import 'providers/user_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/achievement_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/checkin/checkin_screen.dart';
import 'screens/dimensions/dimensions_screen.dart';
import 'screens/shop/shop_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'widgets/onboarding_screen.dart';

class VisualizedLifeApp extends StatelessWidget {
  const VisualizedLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DimensionProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => CheckinProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
      ],
      child: MaterialApp(
        title: '人生打卡系统',
        theme: AppTheme.lightTheme,
        home: const AppEntry(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});
  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool? _showOnboarding;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    try {
      final dbHelper = DatabaseHelper.instance;
      await dbHelper.database;
      final value = await dbHelper.getSetting('onboarding_completed');
      setState(() => _showOnboarding = value != '1');
    } catch (_) {
      setState(() => _showOnboarding = false);
    }
  }

  void _completeOnboarding() async {
    await DatabaseHelper.instance.setSetting('onboarding_completed', '1');
    setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_showOnboarding == true) {
      return OnboardingScreen(onComplete: _completeOnboarding);
    }
    return const MainShell();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    CheckinScreen(),
    DimensionsScreen(),
    ShopScreen(),
    StatsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    try {
      final db = DatabaseHelper.instance;
      await db.database;
      if (!mounted) return;
      await Future.wait([
        context.read<DimensionProvider>().loadDimensions(),
        context.read<TaskProvider>().loadTasks(),
        context.read<CheckinProvider>().loadCheckins(),
        context.read<UserProvider>().loadUserStats(),
        context.read<ShopProvider>().loadShopItems(),
        context.read<AchievementProvider>().loadAchievements(),
      ]);
    } catch (e) {
      debugPrint('Failed to initialize app data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('数据初始化失败，请重启应用')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: '打卡'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: '维度'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: '商城'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: '统计'),
        ],
      ),
    );
  }
}
