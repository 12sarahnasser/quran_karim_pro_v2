import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class QuranPageAyah {
  final int surahNumber;
  final String surahName;
  final int numberInSurah;
  final String text;
  final int juz;

  const QuranPageAyah({
    required this.surahNumber,
    required this.surahName,
    required this.numberInSurah,
    required this.text,
    required this.juz,
  });

  Map<String, dynamic> toJson() => {
    'surahNumber': surahNumber,
    'surahName': surahName,
    'numberInSurah': numberInSurah,
    'text': text,
    'juz': juz,
  };

  factory QuranPageAyah.fromJson(Map<String, dynamic> json) => QuranPageAyah(
    surahNumber: _toInt(json['surahNumber'], 1),
    surahName: (json['surahName'] ?? '').toString(),
    numberInSurah: _toInt(json['numberInSurah'], 1),
    text: (json['text'] ?? '').toString(),
    juz: _toInt(json['juz'], 1),
  );

  static int _toInt(dynamic v, int fallback) =>
      v is int ? v : int.tryParse('$v') ?? fallback;
}

class MushafLastRead {
  final int page;
  final String surahName;
  final int ayah;

  const MushafLastRead({
    required this.page,
    required this.surahName,
    required this.ayah,
  });
}

class MushafProgressStorage {
  static const String boxName = 'quran_box';
  static const String lastPageKey = 'last_read_page';
  static const String lastSurahKey = 'last_read_surah';
  static const String lastAyahKey = 'last_read_ayah';

  static Future<Box<dynamic>> openBox() async {
    if (Hive.isBoxOpen(boxName)) return Hive.box<dynamic>(boxName);
    return Hive.openBox<dynamic>(boxName);
  }

  static Future<void> saveLastRead({
    required int page,
    required String surahName,
    required int ayah,
  }) async {
    final box = await openBox();
    await box.put(lastPageKey, page.clamp(1, 604));
    await box.put(lastSurahKey, surahName);
    await box.put(lastAyahKey, ayah);
  }

  static Future<MushafLastRead> getLastRead() async {
    final box = await openBox();
    return MushafLastRead(
      page: QuranPageAyah._toInt(box.get(lastPageKey), 1),
      surahName: (box.get(lastSurahKey) ?? 'الفاتحة').toString(),
      ayah: QuranPageAyah._toInt(box.get(lastAyahKey), 1),
    );
  }
}

class MushafPrintedTheme {
  final String name;
  final Color outerBg;
  final Color paperBg;
  final Color goldBorder;
  final Color navyAccent;
  final Color softGoldText;
  final Color softSand;
  final Color inkColor;

  const MushafPrintedTheme({
    required this.name,
    required this.outerBg,
    required this.paperBg,
    required this.goldBorder,
    required this.navyAccent,
    required this.softGoldText,
    required this.softSand,
    required this.inkColor,
  });

  static const navyGold = MushafPrintedTheme(
    name: 'كحلي وذهبي',
    outerBg: Color(0xFFF7F4EC),
    paperBg: Color(0xFFFFFEFA),
    goldBorder: Color(0xFFB88B4A),
    navyAccent: Color(0xFF1F3044),
    softGoldText: Color(0xFFF3DFB3),
    softSand: Color(0xFFEDE3CE),
    inkColor: Color(0xFF181818),
  );

  static const nightGold = MushafPrintedTheme(
    name: 'ليلي مذهب',
    outerBg: Color(0xFF10151C),
    paperBg: Color(0xFF161E29),
    goldBorder: Color(0xFFC59B57),
    navyAccent: Color(0xFF0D131A),
    softGoldText: Color(0xFFF2DCAC),
    softSand: Color(0xFF233040),
    inkColor: Color(0xFFF3ECE0),
  );
}

class SurahStartInfo {
  final int number;
  final String name;
  final int startPage;

  const SurahStartInfo(this.number, this.name, this.startPage);
}

const List<int> kJuzStartPages = <int>[
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
  201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
  402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

const List<SurahStartInfo> kSurahStartPages = <SurahStartInfo>[
  SurahStartInfo(1, 'الفاتحة', 1),
  SurahStartInfo(2, 'البقرة', 2),
  SurahStartInfo(3, 'آل عمران', 50),
  SurahStartInfo(4, 'النساء', 77),
  SurahStartInfo(5, 'المائدة', 106),
  SurahStartInfo(6, 'الأنعام', 128),
  SurahStartInfo(7, 'الأعراف', 151),
  SurahStartInfo(8, 'الأنفال', 177),
  SurahStartInfo(9, 'التوبة', 187),
  SurahStartInfo(10, 'يونس', 208),
  SurahStartInfo(11, 'هود', 221),
  SurahStartInfo(12, 'يوسف', 235),
  SurahStartInfo(13, 'الرعد', 249),
  SurahStartInfo(14, 'إبراهيم', 255),
  SurahStartInfo(15, 'الحجر', 262),
  SurahStartInfo(16, 'النحل', 267),
  SurahStartInfo(17, 'الإسراء', 282),
  SurahStartInfo(18, 'الكهف', 293),
  SurahStartInfo(19, 'مريم', 305),
  SurahStartInfo(20, 'طه', 312),
  SurahStartInfo(21, 'الأنبياء', 322),
  SurahStartInfo(22, 'الحج', 332),
  SurahStartInfo(23, 'المؤمنون', 342),
  SurahStartInfo(24, 'النور', 350),
  SurahStartInfo(25, 'الفرقان', 359),
  SurahStartInfo(26, 'الشعراء', 367),
  SurahStartInfo(27, 'النمل', 377),
  SurahStartInfo(28, 'القصص', 385),
  SurahStartInfo(29, 'العنكبوت', 396),
  SurahStartInfo(30, 'الروم', 404),
  SurahStartInfo(31, 'لقمان', 411),
  SurahStartInfo(32, 'السجدة', 415),
  SurahStartInfo(33, 'الأحزاب', 418),
  SurahStartInfo(34, 'سبأ', 428),
  SurahStartInfo(35, 'فاطر', 434),
  SurahStartInfo(36, 'يس', 440),
  SurahStartInfo(37, 'الصافات', 446),
  SurahStartInfo(38, 'ص', 453),
  SurahStartInfo(39, 'الزمر', 458),
  SurahStartInfo(40, 'غافر', 467),
  SurahStartInfo(41, 'فصلت', 477),
  SurahStartInfo(42, 'الشورى', 483),
  SurahStartInfo(43, 'الزخرف', 489),
  SurahStartInfo(44, 'الدخان', 496),
  SurahStartInfo(45, 'الجاثية', 499),
  SurahStartInfo(46, 'الأحقاف', 502),
  SurahStartInfo(47, 'محمد', 507),
  SurahStartInfo(48, 'الفتح', 511),
  SurahStartInfo(49, 'الحجرات', 515),
  SurahStartInfo(50, 'ق', 518),
  SurahStartInfo(51, 'الذاريات', 520),
  SurahStartInfo(52, 'الطور', 523),
  SurahStartInfo(53, 'النجم', 526),
  SurahStartInfo(54, 'القمر', 528),
  SurahStartInfo(55, 'الرحمن', 531),
  SurahStartInfo(56, 'الواقعة', 534),
  SurahStartInfo(57, 'الحديد', 537),
  SurahStartInfo(58, 'المجادلة', 542),
  SurahStartInfo(59, 'الحشر', 545),
  SurahStartInfo(60, 'الممتحنة', 549),
  SurahStartInfo(61, 'الصف', 551),
  SurahStartInfo(62, 'الجمعة', 553),
  SurahStartInfo(63, 'المنافقون', 554),
  SurahStartInfo(64, 'التغابن', 556),
  SurahStartInfo(65, 'الطلاق', 558),
  SurahStartInfo(66, 'التحريم', 560),
  SurahStartInfo(67, 'الملك', 562),
  SurahStartInfo(68, 'القلم', 564),
  SurahStartInfo(69, 'الحاقة', 566),
  SurahStartInfo(70, 'المعارج', 568),
  SurahStartInfo(71, 'نوح', 570),
  SurahStartInfo(72, 'الجن', 572),
  SurahStartInfo(73, 'المزمل', 574),
  SurahStartInfo(74, 'المدثر', 575),
  SurahStartInfo(75, 'القيامة', 577),
  SurahStartInfo(76, 'الإنسان', 578),
  SurahStartInfo(77, 'المرسلات', 580),
  SurahStartInfo(78, 'النبأ', 582),
  SurahStartInfo(79, 'النازعات', 583),
  SurahStartInfo(80, 'عبس', 585),
  SurahStartInfo(81, 'التكوير', 586),
  SurahStartInfo(82, 'الانفطار', 587),
  SurahStartInfo(83, 'المطففين', 587),
  SurahStartInfo(84, 'الانشقاق', 589),
  SurahStartInfo(85, 'البروج', 590),
  SurahStartInfo(86, 'الطارق', 591),
  SurahStartInfo(87, 'الأعلى', 591),
  SurahStartInfo(88, 'الغاشية', 592),
  SurahStartInfo(89, 'الفجر', 593),
  SurahStartInfo(90, 'البلد', 594),
  SurahStartInfo(91, 'الشمس', 595),
  SurahStartInfo(92, 'الليل', 595),
  SurahStartInfo(93, 'الضحى', 596),
  SurahStartInfo(94, 'الشرح', 596),
  SurahStartInfo(95, 'التين', 597),
  SurahStartInfo(96, 'العلق', 597),
  SurahStartInfo(97, 'القدر', 598),
  SurahStartInfo(98, 'البينة', 598),
  SurahStartInfo(99, 'الزلزلة', 599),
  SurahStartInfo(100, 'العاديات', 599),
  SurahStartInfo(101, 'القارعة', 600),
  SurahStartInfo(102, 'التكاثر', 600),
  SurahStartInfo(103, 'العصر', 601),
  SurahStartInfo(104, 'الهمزة', 601),
  SurahStartInfo(105, 'الفيل', 601),
  SurahStartInfo(106, 'قريش', 602),
  SurahStartInfo(107, 'الماعون', 602),
  SurahStartInfo(108, 'الكوثر', 602),
  SurahStartInfo(109, 'الكافرون', 603),
  SurahStartInfo(110, 'النصر', 603),
  SurahStartInfo(111, 'المسد', 603),
  SurahStartInfo(112, 'الإخلاص', 604),
  SurahStartInfo(113, 'الفلق', 604),
  SurahStartInfo(114, 'الناس', 604),
];

class MushafPrintedPageScreen extends StatefulWidget {
  final int initialPage;

  const MushafPrintedPageScreen({super.key, this.initialPage = 1});

  @override
  State<MushafPrintedPageScreen> createState() =>
      _MushafPrintedPageScreenState();
}

class _MushafPrintedPageScreenState extends State<MushafPrintedPageScreen> {
  static const int totalPages = 604;

  MushafPrintedTheme _theme = MushafPrintedTheme.navyGold;

  late final PageController _controller;
  late int _currentPage;
  Box<dynamic>? _box;
  StreamSubscription<BoxEvent>? _wirdPageSub;

  bool _loading = true;
  String? _error;
  List<QuranPageAyah> _ayahs = const <QuranPageAyah>[];

  int? _readSavedWirdPage() {
    if (!Hive.isBoxOpen('wird_box')) return null;
    final raw = Hive.box('wird_box').get('last_wird_page');
    final page = raw is int ? raw : int.tryParse('$raw');
    if (page == null || page < 1) return null;
    return page.clamp(1, totalPages);
  }

  void _jumpToPage(int page, {bool reload = true}) {
    final safePage = page.clamp(1, totalPages);
    final targetIndex = safePage - 1;
    final pageChanged = safePage != _currentPage;

    if (pageChanged) {
      setState(() => _currentPage = safePage);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.hasClients &&
          _controller.page?.round() != targetIndex) {
        _controller.jumpToPage(targetIndex);
      }
    });

    if (reload) {
      _loadPage(safePage);
    }
  }

  void _listenToWirdBox() {
    if (!Hive.isBoxOpen('wird_box')) return;
    final wirdBox = Hive.box('wird_box');
    _wirdPageSub = wirdBox.watch(key: 'last_wird_page').listen((event) {
      if (!mounted || event.deleted) return;
      final raw = event.value;
      final page = raw is int ? raw : int.tryParse('$raw');
      if (page != null && page >= 1) {
        _jumpToPage(page);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final savedWirdPage = _readSavedWirdPage();
    _currentPage = widget.initialPage > 1
        ? widget.initialPage.clamp(1, totalPages)
        : (savedWirdPage ?? widget.initialPage.clamp(1, totalPages));
    _controller = PageController(initialPage: _currentPage - 1);
    _listenToWirdBox();
    _init();
  }

  @override
  void didUpdateWidget(covariant MushafPrintedPageScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final savedWirdPage = _readSavedWirdPage();
    final desiredPage = widget.initialPage > 1
        ? widget.initialPage.clamp(1, totalPages)
        : (savedWirdPage ?? _currentPage);

    if (widget.initialPage != oldWidget.initialPage &&
        desiredPage != _currentPage) {
      _jumpToPage(desiredPage);
    }
  }

  @override
  void dispose() {
    _wirdPageSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      _box = await MushafProgressStorage.openBox();
    } catch (_) {
      _box = null;
    }
    await _loadPage(_currentPage);
  }

  Future<void> _loadPage(int page) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final cacheKey = 'mushaf_page_$page';
    final cached = _box?.get(cacheKey);
    if (cached is String) {
      try {
        final decodedCached = jsonDecode(cached);
        if (decodedCached is List) {
          final list = decodedCached
              .whereType()
              .map(
                (e) => QuranPageAyah.fromJson(Map<String, dynamic>.from(e)),
          )
              .toList();
          if (list.isNotEmpty) {
            if (!mounted) return;
            setState(() {
              _ayahs = list;
              _loading = false;
            });
            await _saveProgress(list);
            return;
          }
        }
      } catch (_) {}
    }

    try {
      final res = await http.get(
        Uri.parse('https://api.alquran.cloud/v1/page/$page/quran-uthmani'),
      );
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');

      final decodedRaw = jsonDecode(res.body);
      if (decodedRaw is! Map) {
        throw Exception('Invalid response format');
      }
      final decoded = Map<String, dynamic>.from(decodedRaw);

      final dataRaw = decoded['data'];
      final data = dataRaw is Map
          ? Map<String, dynamic>.from(dataRaw)
          : <String, dynamic>{};

      final rawAyahs = data['ayahs'] is List
          ? (data['ayahs'] as List)
          : const <dynamic>[];

      final list = rawAyahs.whereType().map((a) {
        final ayahMap = Map<String, dynamic>.from(a);
        final surahRaw = ayahMap['surah'];
        final surah = surahRaw is Map
            ? Map<String, dynamic>.from(surahRaw)
            : <String, dynamic>{};
        return QuranPageAyah(
          surahNumber: QuranPageAyah._toInt(surah['number'], 1),
          surahName: (surah['name'] ?? '').toString(),
          numberInSurah: QuranPageAyah._toInt(ayahMap['numberInSurah'], 1),
          text: (ayahMap['text'] ?? '').toString(),
          juz: QuranPageAyah._toInt(ayahMap['juz'], 1),
        );
      }).toList();

      try {
        await _box?.put(
          cacheKey,
          jsonEncode(list.map((e) => e.toJson()).toList()),
        );
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _ayahs = list;
        _loading = false;
      });
      await _saveProgress(list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'تعذر تحميل الصفحة $page: $e';
        _loading = false;
      });
    }
  }

  Future<void> _saveProgress(List<QuranPageAyah> list) async {
    if (list.isEmpty) return;
    final first = list.first;
    await MushafProgressStorage.saveLastRead(
      page: _currentPage,
      surahName: first.surahName,
      ayah: first.numberInSurah,
    );
  }

  String _toArabicDigits(int number) {
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var s = number.toString();
    for (var i = 0; i < 10; i++) {
      s = s.replaceAll(western[i], eastern[i]);
    }
    return s;
  }

  void _openIndexPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _theme.paperBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        String search = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredSurahs = kSurahStartPages.where((s) {
              final q = search.trim();
              if (q.isEmpty) return true;
              return s.name.contains(q) ||
                  s.number.toString() == q ||
                  _toArabicDigits(s.number) == q;
            }).toList();

            return DefaultTabController(
              length: 2,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.72,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: _theme.goldBorder.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      TabBar(
                        labelColor: _theme.navyAccent,
                        unselectedLabelColor:
                        _theme.inkColor.withValues(alpha: 0.6),
                        indicatorColor: _theme.goldBorder,
                        tabs: const [
                          Tab(text: 'الأجزاء (1–30)'),
                          Tab(text: 'السور (1–114)'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            ListView.separated(
                              itemCount: kJuzStartPages.length,
                              separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final juz = i + 1;
                                final page = kJuzStartPages[i];
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _theme.navyAccent,
                                    foregroundColor: _theme.softGoldText,
                                    child: Text(_toArabicDigits(juz)),
                                  ),
                                  title: Text(
                                    'الجزء ${_toArabicDigits(juz)}',
                                    style: TextStyle(
                                      color: _theme.inkColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'يبدأ من صفحة ${_toArabicDigits(page)}',
                                    style: TextStyle(color: _theme.goldBorder),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _controller.jumpToPage(page - 1);
                                  },
                                );
                              },
                            ),
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: TextField(
                                    onChanged: (v) =>
                                        setModalState(() => search = v),
                                    decoration: InputDecoration(
                                      hintText: 'ابحث باسم السورة أو رقمها...',
                                      prefixIcon: const Icon(Icons.search),
                                      filled: true,
                                      fillColor:
                                      _theme.softSand.withValues(alpha: 0.45),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide:
                                        BorderSide(color: _theme.goldBorder),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: filteredSurahs.length,
                                    separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                    itemBuilder: (_, i) {
                                      final s = filteredSurahs[i];
                                      return ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: _theme.softSand,
                                          foregroundColor: _theme.navyAccent,
                                          child: Text(
                                            _toArabicDigits(s.number),
                                            style: const TextStyle(fontSize: 13),
                                          ),
                                        ),
                                        title: Text(
                                          'سورة ${s.name}',
                                          style: TextStyle(
                                            color: _theme.inkColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        trailing: Text(
                                          'ص ${_toArabicDigits(s.startPage)}',
                                          style:
                                          TextStyle(color: _theme.goldBorder),
                                        ),
                                        onTap: () {
                                          Navigator.pop(ctx);
                                          _controller.jumpToPage(s.startPage - 1);
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final juz = _ayahs.isNotEmpty ? _ayahs.first.juz : 1;
    final surah = _ayahs.isNotEmpty ? _ayahs.first.surahName : '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _theme.outerBg,
        appBar: AppBar(
          backgroundColor: _theme.navyAccent,
          foregroundColor: _theme.softGoldText,
          title: Text(
            '$surah • صفحة ${_toArabicDigits(_currentPage)} • جزء ${_toArabicDigits(juz)}',
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            IconButton(
              tooltip: 'اختيار الجزء أو السورة',
              icon: const Icon(Icons.list_alt_rounded),
              onPressed: _openIndexPicker,
            ),
            IconButton(
              tooltip: 'تغيير الثيم',
              icon: const Icon(Icons.palette_outlined),
              onPressed: () {
                setState(() {
                  _theme = _theme.name == MushafPrintedTheme.navyGold.name
                      ? MushafPrintedTheme.nightGold
                      : MushafPrintedTheme.navyGold;
                });
              },
            ),
          ],
        ),
        body: PageView.builder(
          controller: _controller,
          physics: const PageScrollPhysics(),
          itemCount: totalPages,
          onPageChanged: (index) {
            final page = index + 1;
            setState(() => _currentPage = page);
            _loadPage(page);
          },
          itemBuilder: (_, __) => _buildPrintedPageBody(),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: _theme.navyAccent,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _currentPage > 1
                      ? () => _controller.previousPage(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                  )
                      : null,
                  icon: Icon(Icons.chevron_right, color: _theme.softGoldText),
                  label: Text(
                    'السابقة',
                    style: TextStyle(color: _theme.softGoldText),
                  ),
                ),
                Text(
                  '${_toArabicDigits(_currentPage)} / ${_toArabicDigits(totalPages)}',
                  style: TextStyle(
                    color: _theme.softGoldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _currentPage < totalPages
                      ? () => _controller.nextPage(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                  )
                      : null,
                  icon: Icon(Icons.chevron_left, color: _theme.softGoldText),
                  label: Text(
                    'التالية',
                    style: TextStyle(color: _theme.softGoldText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrintedPageBody() {
    if (_loading && _ayahs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _ayahs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }

    final isSpecialOpening = _currentPage == 1 || _currentPage == 2;

    final groups = <List<QuranPageAyah>>[];
    for (final ayah in _ayahs) {
      if (groups.isEmpty || groups.last.first.surahNumber != ayah.surahNumber) {
        groups.add([ayah]);
      } else {
        groups.last.add(ayah);
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: _theme.paperBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _theme.goldBorder, width: 1.5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final baseFontSize = isSpecialOpening
              ? (constraints.maxWidth / 15.0).clamp(22.0, 30.0)
              : (constraints.maxWidth / 16.5).clamp(19.0, 26.0);

          final children = <Widget>[];

          for (final group in groups) {
            final first = group.first;
            final startsSurah = first.numberInSurah == 1;
            final showBasmala = startsSurah &&
                first.surahNumber != 1 &&
                first.surahNumber != 9;

            if (startsSurah) {
              children.add(
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10, top: 4),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: _theme.navyAccent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _theme.goldBorder),
                  ),
                  child: Text(
                    first.surahName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: _theme.softGoldText,
                    ),
                  ),
                ),
              );
            }

            if (showBasmala) {
              children.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      color: _theme.navyAccent,
                    ),
                  ),
                ),
              );
            }

            final spans = <InlineSpan>[];
            for (final a in group) {
              var ayahText = a.text.trim();
              if (showBasmala && a.numberInSurah == 1) {
                ayahText = ayahText
                    .replaceFirst(
                  RegExp(
                    r'^بِسْمِ\s+ٱللَّهِ\s+ٱلرَّحْمَٰنِ\s+ٱلرَّحِيمِ\s*',
                  ),
                  '',
                )
                    .trim();
              }

              spans.add(TextSpan(text: '$ayahText '));
              spans.add(
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _theme.softSand,
                      shape: BoxShape.circle,
                      border: Border.all(color: _theme.goldBorder, width: 1.1),
                    ),
                    child: Text(
                      _toArabicDigits(a.numberInSurah),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _theme.navyAccent,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              );
              spans.add(const TextSpan(text: ' '));
            }

            children.add(
              Text.rich(
                TextSpan(children: spans),
                textAlign:
                isSpecialOpening ? TextAlign.center : TextAlign.justify,
                strutStyle: StrutStyle(
                  fontSize: baseFontSize,
                  height: 2.05,
                  forceStrutHeight: true,
                ),
                style: TextStyle(
                  fontSize: baseFontSize,
                  height: 2.05,
                  color: _theme.inkColor,
                ),
              ),
            );
          }

          final column = Column(
            mainAxisAlignment: isSpecialOpening
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: column,
            ),
          );
        },
      ),
    );
  }
}