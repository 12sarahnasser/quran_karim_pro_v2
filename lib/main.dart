import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:quran_karim_pro/features/hadith/hadith_library_screen.dart';
import 'package:quran_karim_pro/features/prayer/prayer_qibla_hijri_screen.dart';
import 'package:quran_karim_pro/features/quran/quran_juz_screen.dart';
import 'package:quran_karim_pro/screens/hajj_umrah_guide_screen.dart';
import 'package:quran_karim_pro/services/adhan_notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'adhkar_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/wird/wird_screen.dart';
import 'mushaf_printed_page_screen.dart' hide AdhkarScreen;
import 'quran_recitations_screen.dart';
import 'services/wird_screen.dart';

final ValueNotifier<int?> targetMushafPageNotifier = ValueNotifier<int?>(null);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('wird_box');
  await Hive.openBox('settings_box');

  // تحميل حالة الوِرد والختمة من Hive قبل تشغيل الواجهة
  await WirdController.instance.load();

  tz.initializeTimeZones();

  // تهيئة خدمة الأذان والقناة الصوتية قبل تشغيل التطبيق
  await AdhanNotificationService.instance.init();

  runApp(const ProviderScope(child: QuranKarimApp()));
}

class QuranKarimApp extends StatelessWidget {
  const QuranKarimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'القرآن الكريم - وِرد وأذان',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F6E56),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F6E56),
        brightness: Brightness.dark,
      ),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final clampedScaler = mq.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.25,
        );
        return MediaQuery(
          data: mq.copyWith(textScaler: clampedScaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(nextScreen: HomeShell()),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 1;
  int _navigationNonce = 0;

  void _openMushafAtPage(int page) {
    final safePage = page < 1 ? 1 : page;
    final box = Hive.box('wird_box');
    box.put('last_wird_page', safePage);
    _navigationNonce++;
    targetMushafPageNotifier.value = safePage;
    setState(() => _currentIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      ValueListenableBuilder<int?>(
        valueListenable: targetMushafPageNotifier,
        builder: (context, targetPage, _) {
          return MushafPrintedPageScreen(
            key: ValueKey('mushaf_${targetPage ?? 'default'}_$_navigationNonce'),
          );
        },
      ),
      ListenableBuilder(
        listenable: WirdController.instance,
        builder: (context, _) {
          return WirdScreen(
            onOpenMushafPage: _openMushafAtPage,
            onContinueReading: () => _openMushafAtPage(
              WirdController.instance.currentJuzInfo.startPage,
            ),
          );
        },
      ),
      const AdhkarScreen(),
      const PrayerQiblaHijriScreen(),
      const HadithLibraryScreen(),
      const QuranRecitationsScreen(),
      const HajjUmrahGuideScreen(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
            NavigationDestination(icon: Icon(Icons.checklist_rtl), label: 'الوِرد'),
            NavigationDestination(icon: Icon(Icons.auto_stories), label: 'أذكار'),
            NavigationDestination(icon: Icon(Icons.mosque), label: 'الصلاة'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'أحاديث'),
            NavigationDestination(icon: Icon(Icons.headphones), label: 'التلاوات'),
            NavigationDestination(
              icon: Icon(Icons.account_balance),
              selectedIcon: Icon(Icons.account_balance),
              label: 'الحج والعمرة',
            ),
          ],
        ),
      ),
    );
  }
}