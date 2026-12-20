import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DhikrEntry {
  final String id;
  final String category;
  final String title;
  final String text;
  final int targetCount;
  final String? source;

  const DhikrEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.targetCount,
    this.source,
  });
}

const List<String> kDhikrCategories = [
  'الكل',
  'الصباح',
  'المساء',
  'دعاء المتوفى',
  'الرقية الشرعية',
  'ركوب الدابة والسيارة',
  'السفر',
  'ختم الصلاة',
  'أذكار المسجد',
  'أدعية قرآنية',
  'الاستيقاظ',
  'النوم',
  'أدعية مأثورة',
];

const List<DhikrEntry> kAdhkarEntries = [
  DhikrEntry(
    id: 'morning_1',
    category: 'الصباح',
    title: 'إصباح الملك لله',
    text:
    'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'morning_2',
    category: 'الصباح',
    title: 'سيد الاستغفار',
    text:
    'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    targetCount: 1,
    source: 'صحيح البخاري',
  ),
  DhikrEntry(
    id: 'evening_1',
    category: 'المساء',
    title: 'إمساء الملك لله',
    text:
    'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'evening_2',
    category: 'المساء',
    title: 'التعوذ بكلمات الله',
    text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
    targetCount: 3,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'deceased_1',
    category: 'دعاء المتوفى',
    title: 'دعاء للميت بالرحمة والمغفرة',
    text:
    'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ، وَعَافِهِ وَاعْفُ عَنْهُ، وَأَكْرِمْ نُزُلَهُ، وَوَسِّعْ مُدْخَلَهُ، وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِ مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الْأَبْيَضُ مِنَ الدَّنَسِ.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'ruqyah_1',
    category: 'الرقية الشرعية',
    title: 'رقية النبي ﷺ',
    text:
    'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَأْسَ، اشْفِ أَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَمًا.',
    targetCount: 3,
    source: 'متفق عليه',
  ),
  DhikrEntry(
    id: 'ruqyah_2',
    category: 'الرقية الشرعية',
    title: 'بسم الله أرقيك',
    text:
    'بِاسْمِ اللَّهِ أَرْقِيكَ، مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ، مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنِ حَاسِدٍ، اللَّهُ يَشْفِيكَ، بِاسْمِ اللَّهِ أَرْقِيكَ.',
    targetCount: 3,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'ride_1',
    category: 'ركوب الدابة والسيارة',
    title: 'دعاء الركوب',
    text:
    'بِسْمِ اللَّهِ، الْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ.',
    targetCount: 1,
    source: 'القرآن الكريم • سنن أبي داود',
  ),
  DhikrEntry(
    id: 'travel_1',
    category: 'السفر',
    title: 'دعاء السفر',
    text:
    'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'prayer_end_1',
    category: 'ختم الصلاة',
    title: 'الاستغفار والسلام',
    text:
    'أَسْتَغْفِرُ اللَّهَ (ثَلَاثًا)، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'prayer_end_2',
    category: 'ختم الصلاة',
    title: 'التهليل بعد الصلاة',
    text:
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ وَلَا مُعْطِيَ لِمَا مَنَعْتَ.',
    targetCount: 1,
    source: 'متفق عليه',
  ),
  DhikrEntry(
    id: 'mosque_1',
    category: 'أذكار المسجد',
    title: 'دعاء دخول المسجد',
    text: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'mosque_2',
    category: 'أذكار المسجد',
    title: 'دعاء الخروج من المسجد',
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ.',
    targetCount: 1,
    source: 'صحيح مسلم',
  ),
  DhikrEntry(
    id: 'quran_dua_1',
    category: 'أدعية قرآنية',
    title: 'ربنا آتنا في الدنيا حسنة',
    text:
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ.',
    targetCount: 3,
    source: 'سورة البقرة: 201',
  ),
  DhikrEntry(
    id: 'quran_dua_2',
    category: 'أدعية قرآنية',
    title: 'رب اشرح لي صدري',
    text:
    'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي يَفْقَهُوا قَوْلِي.',
    targetCount: 3,
    source: 'سورة طه: 25-28',
  ),
  DhikrEntry(
    id: 'wake_1',
    category: 'الاستيقاظ',
    title: 'الحمد لله الذي أحيانا',
    text:
    'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
    targetCount: 1,
    source: 'صحيح البخاري',
  ),
  DhikrEntry(
    id: 'sleep_1',
    category: 'النوم',
    title: 'باسمك اللهم أموت وأحيا',
    text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
    targetCount: 1,
    source: 'صحيح البخاري',
  ),
  DhikrEntry(
    id: 'mathoor_1',
    category: 'أدعية مأثورة',
    title: 'يا مقلب القلوب',
    text: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ.',
    targetCount: 3,
    source: 'سنن الترمذي',
  ),
  DhikrEntry(
    id: 'mathoor_2',
    category: 'أدعية مأثورة',
    title: 'اللهم إني أسألك الهدى والتقى',
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى.',
    targetCount: 3,
    source: 'صحيح مسلم',
  ),
];

const List<String> kTasbihPhrases = [
  'سُبْحَانَ اللَّهِ',
  'الْحَمْدُ لِلَّهِ',
  'اللَّهُ أَكْبَرُ',
  'لَا إِلَهَ إِلَّا اللَّهُ',
  'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
];

const List<int> kTasbihTargets = [33, 100, 500, 1000];

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen>
    with SingleTickerProviderStateMixin {
  static const Color navy = Color(0xFF1F3044);
  static const Color gold = Color(0xFFB88B4A);
  static const Color softGold = Color(0xFFF3DFB3);
  static const Color paper = Color(0xFFFFFEFA);
  static const Color bg = Color(0xFFF7F4EC);

  late final TabController _tabController;

  String _selectedCategory = 'الكل';
  String _search = '';
  bool _favoritesOnly = false;

  Box<dynamic>? _box;
  Set<String> _favorites = <String>{};
  Map<String, int> _counts = <String, int>{};

  // حالة السبحة الإلكترونية
  int _tasbihPhraseIndex = 0;
  int _tasbihTarget = 33;
  int _tasbihCount = 0;
  int _tasbihTotal = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStorage();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStorage() async {
    try {
      _box = Hive.isBoxOpen('quran_box')
          ? Hive.box<dynamic>('quran_box')
          : await Hive.openBox<dynamic>('quran_box');

      final rawFavs = _box?.get('fav_adhkar_v2');
      if (rawFavs is List) {
        _favorites = rawFavs.map((e) => e.toString()).toSet();
      }

      final rawCounts = _box?.get('adhkar_counts_v2');
      if (rawCounts is Map) {
        _counts = rawCounts.map(
              (k, v) => MapEntry(k.toString(), int.tryParse(v.toString()) ?? 0),
        );
      }

      _tasbihPhraseIndex =
          ((_box?.get('tasbih_phrase_idx') as int?) ?? 0)
              .clamp(0, kTasbihPhrases.length - 1);
      _tasbihTarget = (_box?.get('tasbih_target') as int?) ?? 33;
      _tasbihCount = (_box?.get('tasbih_count') as int?) ?? 0;
      _tasbihTotal = (_box?.get('tasbih_total') as int?) ?? 0;

      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _saveCounts() async {
    try {
      await _box?.put('adhkar_counts_v2', _counts);
    } catch (_) {}
  }

  Future<void> _incrementDhikr(DhikrEntry item) async {
    final next = (_counts[item.id] ?? 0) + 1;
    setState(() => _counts[item.id] = next);
    if (next == item.targetCount) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    await _saveCounts();
  }

  Future<void> _resetDhikrCount(String id) async {
    setState(() => _counts[id] = 0);
    await _saveCounts();
  }

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (_favorites.contains(id)) {
        _favorites.remove(id);
      } else {
        _favorites.add(id);
      }
    });
    try {
      await _box?.put('fav_adhkar_v2', _favorites.toList());
    } catch (_) {}
  }

  Future<void> _tapTasbih() async {
    setState(() {
      _tasbihCount += 1;
      _tasbihTotal += 1;
      if (_tasbihCount >= _tasbihTarget) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    });
    try {
      await _box?.put('tasbih_count', _tasbihCount);
      await _box?.put('tasbih_total', _tasbihTotal);
    } catch (_) {}
  }

  Future<void> _resetTasbihCycle() async {
    setState(() => _tasbihCount = 0);
    try {
      await _box?.put('tasbih_count', 0);
    } catch (_) {}
  }

  Future<void> _changeTasbihPhrase(int index) async {
    setState(() {
      _tasbihPhraseIndex = index;
      _tasbihCount = 0;
    });
    try {
      await _box?.put('tasbih_phrase_idx', index);
      await _box?.put('tasbih_count', 0);
    } catch (_) {}
  }

  Future<void> _changeTasbihTarget(int target) async {
    setState(() {
      _tasbihTarget = target;
      if (_tasbihCount > target) _tasbihCount = 0;
    });
    try {
      await _box?.put('tasbih_target', target);
      await _box?.put('tasbih_count', _tasbihCount);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: softGold,
          title: const Text('الأذكار والسبحة الإلكترونية'),
          actions: [
            IconButton(
              tooltip: 'المفضلة فقط',
              icon: Icon(_favoritesOnly ? Icons.bookmark : Icons.bookmark_border),
              onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: softGold,
            labelColor: softGold,
            unselectedLabelColor: softGold.withValues(alpha: 0.65),
            tabs: const [
              Tab(icon: Icon(Icons.menu_book_rounded), text: 'الأذكار والأدعية'),
              Tab(icon: Icon(Icons.fingerprint), text: 'السبحة الإلكترونية'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildAdhkarTab(),
            _buildTasbihTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildAdhkarTab() {
    final q = _search.trim();
    final filtered = kAdhkarEntries.where((item) {
      if (_favoritesOnly && !_favorites.contains(item.id)) return false;
      if (_selectedCategory != 'الكل' && item.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.text.contains(q) ||
          item.title.contains(q) ||
          item.category.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'ابحث في الأذكار، الأدعية، أو الرقية...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: paper,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: gold),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            scrollDirection: Axis.horizontal,
            itemCount: kDhikrCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = kDhikrCategories[i];
              final active = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: active,
                selectedColor: navy,
                backgroundColor: paper,
                side: const BorderSide(color: gold),
                labelStyle: TextStyle(
                  color: active ? softGold : navy,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('لا توجد نتائج مطابقة.'))
              : ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 18),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final item = filtered[i];
              final count = _counts[item.id] ?? 0;
              final done = count >= item.targetCount;
              final isFav = _favorites.contains(item.id);

              return Card(
                color: paper,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: done ? Colors.green : gold),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: navy,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                item.category,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: softGold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (item.source != null) ...[
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                item.source!,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          IconButton(
                            tooltip: 'نسخ',
                            icon: const Icon(Icons.copy, color: navy),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text:
                                  '${item.text}\n(${item.category}${item.source != null ? ' - ${item.source}' : ''})',
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم النسخ'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            tooltip: 'المفضلة',
                            icon: Icon(
                              isFav
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: gold,
                            ),
                            onPressed: () => _toggleFavorite(item.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.text,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.9,
                          color: Color(0xFF181818),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                done ? Colors.green[700] : navy,
                                foregroundColor: softGold,
                              ),
                              onPressed: () => _incrementDhikr(item),
                              icon: Icon(
                                done
                                    ? Icons.check_circle
                                    : Icons.touch_app,
                              ),
                              label: Text(
                                'العداد: $count / ${item.targetCount}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'تصفير',
                            onPressed: () => _resetDhikrCount(item.id),
                            icon: const Icon(Icons.refresh, color: navy),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTasbihTab() {
    final phrase = kTasbihPhrases[_tasbihPhraseIndex];
    final progress =
    _tasbihTarget == 0 ? 0.0 : (_tasbihCount / _tasbihTarget).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kTasbihPhrases.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final active = i == _tasbihPhraseIndex;
                return ChoiceChip(
                  label: Text(kTasbihPhrases[i]),
                  selected: active,
                  selectedColor: navy,
                  backgroundColor: paper,
                  side: const BorderSide(color: gold),
                  labelStyle: TextStyle(
                    color: active ? softGold : navy,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => _changeTasbihPhrase(i),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: kTasbihTargets.map((target) {
              final active = target == _tasbihTarget;
              return ChoiceChip(
                label: Text('هدف $target'),
                selected: active,
                selectedColor: gold,
                backgroundColor: paper,
                side: const BorderSide(color: gold),
                labelStyle: TextStyle(
                  color: active ? Colors.white : navy,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => _changeTasbihTarget(target),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Card(
            color: paper,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: gold, width: 1.4),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
              child: Column(
                children: [
                  Text(
                    phrase,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 190,
                    height: 190,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 190,
                          height: 190,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor: softGold.withValues(alpha: 0.45),
                            color: gold,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_tasbihCount',
                              style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            Text(
                              'من $_tasbihTarget',
                              style: TextStyle(
                                fontSize: 13,
                                color: navy.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: navy,
                        foregroundColor: softGold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _tapTasbih,
                      icon: const Icon(Icons.fingerprint, size: 28),
                      label: const Text(
                        'سبّح الآن',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'إجمالي التسبيح: $_tasbihTotal',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: navy,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _resetTasbihCycle,
                        icon: const Icon(Icons.refresh, color: gold),
                        label: const Text(
                          'تصفير الدورة',
                          style: TextStyle(color: navy),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}