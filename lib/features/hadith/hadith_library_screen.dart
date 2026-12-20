import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class NarratorProfile {
  final String id;
  final String name;
  final String title;
  final String note;

  const NarratorProfile({
    required this.id,
    required this.name,
    required this.title,
    required this.note,
  });
}

class UnifiedHadithItem {
  final String id;
  final String narratorId;
  final String narratorName;
  final String topic;
  final String source;
  final String text;
  final String? benefit;

  const UnifiedHadithItem({
    required this.id,
    required this.narratorId,
    required this.narratorName,
    required this.topic,
    required this.source,
    required this.text,
    this.benefit,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'narratorId': narratorId,
    'narratorName': narratorName,
    'topic': topic,
    'source': source,
    'text': text,
    'benefit': benefit,
  };

  factory UnifiedHadithItem.fromJson(Map<String, dynamic> json) =>
      UnifiedHadithItem(
        id: (json['id'] ?? '').toString(),
        narratorId: (json['narratorId'] ?? 'abu_hurairah').toString(),
        narratorName:
        (json['narratorName'] ?? 'أبو هريرة رضي الله عنه').toString(),
        topic: (json['topic'] ?? 'عام').toString(),
        source: (json['source'] ?? 'صحيح البخاري').toString(),
        text: (json['text'] ?? '').toString(),
        benefit: json['benefit']?.toString(),
      );
}

const List<NarratorProfile> kNarrators = [
  NarratorProfile(
    id: 'all',
    name: 'كل الرواة',
    title: 'مختارات من الصحابة',
    note: 'عرض الأحاديث من مختلف الصحابة المروي عنهم.',
  ),
  NarratorProfile(
    id: 'abu_hurairah',
    name: 'أبو هريرة رضي الله عنه',
    title: 'من أكثر الصحابة رواية',
    note: 'لازم النبي ﷺ سنين طويلة وحفظ عنه علماً كثيراً.',
  ),
  NarratorProfile(
    id: 'aisha',
    name: 'عائشة رضي الله عنها',
    title: 'أم المؤمنين',
    note: 'مرجع عظيم في أحكام البيت والعبادات والأخلاق.',
  ),
  NarratorProfile(
    id: 'ibn_umar',
    name: 'عبد الله بن عمر رضي الله عنهما',
    title: 'شديد التحري والاتباع',
    note: 'معروف بدقته في تتبع آثار النبي ﷺ.',
  ),
  NarratorProfile(
    id: 'anas',
    name: 'أنس بن مالك رضي الله عنه',
    title: 'خادم رسول الله ﷺ',
    note: 'خدم النبي ﷺ عشر سنين ونقل شمائله وأحاديثه.',
  ),
  NarratorProfile(
    id: 'jabir',
    name: 'جابر بن عبد الله رضي الله عنهما',
    title: 'صحابي جليل',
    note: 'من المكثرين في الرواية خاصة في الحج والمغازي.',
  ),
];

final List<UnifiedHadithItem> kCompanionHadiths = [
  const UnifiedHadithItem(
    id: 'h_1',
    narratorId: 'abu_hurairah',
    narratorName: 'أبو هريرة رضي الله عنه',
    topic: 'الذكر والفضل',
    source: 'صحيح البخاري',
    text:
    'كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ، حَبِيبَتَانِ إِلَى الرَّحْمَنِ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
    benefit: 'فضل التسبيح والتحميد.',
  ),
  const UnifiedHadithItem(
    id: 'h_2',
    narratorId: 'aisha',
    narratorName: 'عائشة رضي الله عنها',
    topic: 'العمل الصالح',
    source: 'صحيح البخاري ومسلم',
    text: 'أَحَبُّ الْأَعْمَالِ إِلَى اللَّهِ تَعَالَى أَدْوَمُهَا وَإِنْ قَلَّ.',
    benefit: 'الاستمرارية في العمل الصالح.',
  ),
  UnifiedHadithItem(
    id: 'h_3',
    narratorId: 'ibn_umar',
    narratorName: 'عبد الله بن عمر رضي الله عنهما',
    topic: 'أركان الإسلام',
    source: 'صحيح الباري ومسلم'.replaceAll('الباري', 'البخاري'),
    text:
    'بُنِيَ الْإِسْلَامُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَنَّ مُحَمَّداً رَسُولُ اللَّهِ، وَإِقَامِ الصَّلَاةِ، وَإِيتَاءِ الزَّكَاةِ، وَالْحَجِّ، وَصَوْمِ رَمَضَانَ.',
    benefit: 'أركان الإسلام الخمسة.',
  ),
  const UnifiedHadithItem(
    id: 'h_4',
    narratorId: 'anas',
    narratorName: 'أنس بن مالك رضي الله عنه',
    topic: 'الأخلاق',
    source: 'صحيح البخاري ومسلم',
    text:
    'لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ.',
    benefit: 'سلامة الصدر وحب الخير للناس.',
  ),
  const UnifiedHadithItem(
    id: 'h_5',
    narratorId: 'jabir',
    narratorName: 'جابر بن عبد الله رضي الله عنهما',
    topic: 'الخير والصدقة',
    source: 'صحيح مسلم',
    text: 'كُلُّ مَعْرُوفٍ صَدَقَةٌ.',
    benefit: 'سعة أبواب الخير والصدقة.',
  ),
];

const List<UnifiedHadithItem> kBukhariAbuHurairahHadiths = [
  UnifiedHadithItem(
    id: 'bh_1',
    narratorId: 'abu_hurairah',
    narratorName: 'أبو هريرة رضي الله عنه',
    topic: 'الذكر والفضل',
    source: 'صحيح البخاري',
    text:
    'كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ، حَبِيبَتَانِ إِلَى الرَّحْمَنِ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
    benefit: 'من أيسر أذكار اليوم والليلة وأعظمها أجراً.',
  ),
  UnifiedHadithItem(
    id: 'bh_2',
    narratorId: 'abu_hurairah',
    narratorName: 'أبو هريرة رضي الله عنه',
    topic: 'الإيمان والأخلاق',
    source: 'صحيح البخاري',
    text:
    'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْراً أَوْ لِيَصْمُتْ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيُكْرِمْ جَارَهُ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيُكْرِمْ ضَيْفَهُ.',
    benefit: 'جامع لآداب اللسان وحقوق الجار والضيف.',
  ),
  UnifiedHadithItem(
    id: 'bh_3',
    narratorId: 'abu_hurairah',
    narratorName: 'أبو هريرة رضي الله عنه',
    topic: 'العلم والعمل',
    source: 'صحيح البخاري',
    text:
    'مَا مِنْ يَوْمٍ يُصْبِحُ الْعِبَادُ فِيهِ إِلَّا مَلَكَانِ يَنْزِلَانِ، فَيَقُولُ أَحَدُهُمَا: اللَّهُمَّ أَعْطِ مُنْفِقاً خَلَفاً، وَيَقُولُ الْآخَرُ: اللَّهُمَّ أَعْطِ مُمْسِكاً تَلَفاً.',
    benefit: 'حثّ على الإنفاق والصدقة في سبيل الله.',
  ),
  UnifiedHadithItem(
    id: 'bh_4',
    narratorId: 'abu_hurairah',
    narratorName: 'أبو هريرة رضي الله عنه',
    topic: 'الذكر والفضل',
    source: 'صحيح البخاري',
    text:
    'أَقْرَبُ مَا يَكُونُ الْعَبْدُ مِنْ رَبِّهِ وَهُوَ سَاجِدٌ، فَأَكْثِرُوا الدُّعَاءَ.',
    benefit: 'بيان شرف السجود ومناسبة الإكثار فيه من الدعاء.',
  ),
  UnifiedHadithItem(
    id: 'bh_5',
    narratorId: 'abu_hurairah',
    narratorName: 'أبو هريرة رضي الله عنه',
    topic: 'الإيمان والأخلاق',
    source: 'صحيح البخاري',
    text:
    'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ.',
    benefit: 'القوة الحقيقية في ضبط النفس وكظم الغيظ.',
  ),
];

class HadithLibraryScreen extends StatefulWidget {
  final int initialTabIndex;

  const HadithLibraryScreen({super.key, this.initialTabIndex = 0});

  @override
  State<HadithLibraryScreen> createState() => _HadithLibraryScreenState();
}

class _HadithLibraryScreenState extends State<HadithLibraryScreen>
    with SingleTickerProviderStateMixin {
  static const Color navy = Color(0xFF1F3044);
  static const Color gold = Color(0xFFB88B4A);
  static const Color softGold = Color(0xFFF3DFB3);
  static const Color paper = Color(0xFFFFFEFA);
  static const Color bg = Color(0xFFF7F4EC);

  late final TabController _tabController;

  String _search = '';
  bool _favoritesOnly = false;
  bool _syncing = false;

  String _selectedNarratorId = 'all';
  String _selectedTopic = 'الكل';

  Box<dynamic>? _box;
  Set<String> _companionFavs = <String>{};
  Set<String> _bukhariFavs = <String>{};
  List<UnifiedHadithItem> _bukhariList =
  List<UnifiedHadithItem>.from(kBukhariAbuHurairahHadiths);

  static const List<String> _topics = [
    'الكل',
    'الذكر والفضل',
    'الإيمان والأخلاق',
    'العلم والعمل',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    )..addListener(() {
      if (mounted) setState(() {});
    });
    _initStorageAndSync();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initStorageAndSync() async {
    try {
      _box = Hive.isBoxOpen('quran_box')
          ? Hive.box<dynamic>('quran_box')
          : await Hive.openBox<dynamic>('quran_box');

      final rawCompFavs = _box?.get('fav_companions_hadiths');
      if (rawCompFavs is List) {
        _companionFavs = rawCompFavs.map((e) => e.toString()).toSet();
      }

      final rawBukhariFavs = _box?.get('fav_hadiths_bukhari_hr');
      if (rawBukhariFavs is List) {
        _bukhariFavs = rawBukhariFavs.map((e) => e.toString()).toSet();
      }

      final cachedList = _box?.get('cached_hadiths_bukhari_hr');
      if (cachedList is String) {
        final decoded = jsonDecode(cachedList);
        if (decoded is List && decoded.isNotEmpty) {
          _bukhariList = decoded
              .whereType()
              .map(
                (m) => UnifiedHadithItem.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
              .toList();
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}

    await _syncRemoteBukhari();
  }

  Future<void> _syncRemoteBukhari() async {
    if (!mounted) return;
    setState(() => _syncing = true);
    try {
      final res = await http
          .get(
        Uri.parse(
          'https://hadithapi.com/api/hadiths?book=sahih-al-bukhari&paginate=10',
        ),
      )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final data = body is Map ? body['hadiths'] : null;
        final items = data is Map ? data['data'] : null;
        if (items is List && items.isNotEmpty) {
          final remote = <UnifiedHadithItem>[];
          for (final raw in items) {
            if (raw is! Map) continue;
            final arText = (raw['hadithArabic'] ?? '').toString().trim();
            final narrator = (raw['englishNarrator'] ?? '').toString();
            if (arText.isEmpty) continue;
            final isAbuHurairah = arText.contains('أبي هريرة') ||
                arText.contains('أبو هريرة') ||
                narrator.toLowerCase().contains('abu huraira');
            if (!isAbuHurairah) continue;
            remote.add(
              UnifiedHadithItem(
                id: 'remote_${raw['id'] ?? remote.length}',
                narratorId: 'abu_hurairah',
                narratorName: 'أبو هريرة رضي الله عنه',
                topic: 'صحيح البخاري',
                source: 'صحيح البخاري',
                text: arText,
              ),
            );
          }
          if (remote.isNotEmpty) {
            final merged = <UnifiedHadithItem>[
              ...kBukhariAbuHurairahHadiths,
              ...remote.where(
                    (r) => !kBukhariAbuHurairahHadiths.any((k) => k.text == r.text),
              ),
            ];
            await _box?.put(
              'cached_hadiths_bukhari_hr',
              jsonEncode(merged.map((e) => e.toJson()).toList()),
            );
            if (mounted) setState(() => _bukhariList = merged);
          }
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _toggleFav(String id, {required bool isBukhariTab}) async {
    setState(() {
      final target = isBukhariTab ? _bukhariFavs : _companionFavs;
      if (target.contains(id)) {
        target.remove(id);
      } else {
        target.add(id);
      }
    });
    try {
      final key =
      isBukhariTab ? 'fav_hadiths_bukhari_hr' : 'fav_companions_hadiths';
      final value =
      isBukhariTab ? _bukhariFavs.toList() : _companionFavs.toList();
      await _box?.put(key, value);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isBukhariTab = _tabController.index == 1;
    final q = _search.trim();

    final currentProfile = kNarrators.firstWhere(
          (n) => n.id == _selectedNarratorId,
      orElse: () => kNarrators.first,
    );

    final companionFiltered = kCompanionHadiths.where((h) {
      if (_favoritesOnly && !_companionFavs.contains(h.id)) return false;
      if (_selectedNarratorId != 'all' && h.narratorId != _selectedNarratorId) {
        return false;
      }
      if (q.isEmpty) return true;
      return h.text.contains(q) ||
          h.source.contains(q) ||
          h.narratorName.contains(q);
    }).toList();

    final bukhariFiltered = _bukhariList.where((h) {
      if (_favoritesOnly && !_bukhariFavs.contains(h.id)) return false;
      if (_selectedTopic != 'الكل' && h.topic != _selectedTopic) return false;
      if (q.isEmpty) return true;
      return h.text.contains(q) ||
          h.topic.contains(q) ||
          (h.benefit?.contains(q) ?? false);
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: softGold,
          title: Text(
            isBukhariTab
                ? 'البخاري • مرويات أبي هريرة'
                : 'رواة الحديث النبوي',
          ),
          actions: [
            IconButton(
              tooltip: 'المفضلة فقط',
              icon: Icon(
                _favoritesOnly ? Icons.bookmark : Icons.bookmark_border,
              ),
              onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            ),
            if (isBukhariTab)
              IconButton(
                tooltip: 'تحديث',
                icon: _syncing
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: softGold,
                  ),
                )
                    : const Icon(Icons.sync),
                onPressed: _syncing ? null : _syncRemoteBukhari,
              ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: softGold,
            labelColor: softGold,
            unselectedLabelColor: softGold.withValues(alpha: 0.65),
            tabs: const [
              Tab(text: 'أحاديث الصحابة'),
              Tab(text: 'البخاري • أبو هريرة'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: isBukhariTab
                      ? 'ابحث في أحاديث أبي هريرة في البخاري...'
                      : 'ابحث باسم الصحابي أو في متن الحديث...',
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
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCompanionsTab(currentProfile, companionFiltered),
                  _buildBukhariTab(bukhariFiltered),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanionsTab(
      NarratorProfile currentProfile,
      List<UnifiedHadithItem> items,
      ) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            scrollDirection: Axis.horizontal,
            itemCount: kNarrators.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final n = kNarrators[i];
              final active = n.id == _selectedNarratorId;
              return ChoiceChip(
                label: Text(n.name),
                selected: active,
                selectedColor: navy,
                backgroundColor: paper,
                side: const BorderSide(color: gold),
                labelStyle: TextStyle(
                  color: active ? softGold : navy,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _selectedNarratorId = n.id),
              );
            },
          ),
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(12, 2, 12, 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: gold.withValues(alpha: 0.7)),
          ),
          child: Text(
            '${currentProfile.name} (${currentProfile.title}) — ${currentProfile.note}',
            style: const TextStyle(fontSize: 12.5, color: navy),
          ),
        ),
        Expanded(
          child: _buildHadithList(
            items: items,
            favorites: _companionFavs,
            isBukhariTab: false,
            emptyMessage: 'لا توجد أحاديث مطابقة.',
          ),
        ),
      ],
    );
  }

  Widget _buildBukhariTab(List<UnifiedHadithItem> items) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            scrollDirection: Axis.horizontal,
            itemCount: _topics.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final topic = _topics[i];
              final active = topic == _selectedTopic;
              return ChoiceChip(
                label: Text(topic),
                selected: active,
                selectedColor: navy,
                backgroundColor: paper,
                side: const BorderSide(color: gold),
                labelStyle: TextStyle(
                  color: active ? softGold : navy,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _selectedTopic = topic),
              );
            },
          ),
        ),
        Expanded(
          child: _buildHadithList(
            items: items,
            favorites: _bukhariFavs,
            isBukhariTab: true,
            emptyMessage: 'لا توجد أحاديث مطابقة للبحث.',
          ),
        ),
      ],
    );
  }

  Widget _buildHadithList({
    required List<UnifiedHadithItem> items,
    required Set<String> favorites,
    required bool isBukhariTab,
    required String emptyMessage,
  }) {
    if (items.isEmpty) {
      return Center(child: Text(emptyMessage));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final h = items[i];
        final isFav = favorites.contains(h.id);
        final badgeText = isBukhariTab
            ? '${h.source} • ${h.topic}'
            : h.narratorName;

        return Card(
          color: paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: gold),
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
                          badgeText,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: softGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isBukhariTab)
                      Flexible(
                        child: Text(
                          h.source,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'نسخ الحديث',
                      icon: const Icon(Icons.copy, color: navy),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(
                            text: '${h.text}\n(${h.narratorName} - ${h.source})',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم نسخ الحديث'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'حفظ في المفضلة',
                      icon: Icon(
                        isFav ? Icons.bookmark : Icons.bookmark_border,
                        color: gold,
                      ),
                      onPressed: () =>
                          _toggleFav(h.id, isBukhariTab: isBukhariTab),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  h.text,
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.9,
                    color: Color(0xFF181818),
                  ),
                ),
                if (isBukhariTab) ...[
                  const SizedBox(height: 10),
                  Text(
                    'الراوي: ${h.narratorName}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: navy.withValues(alpha: 0.8),
                    ),
                  ),
                ],
                if (h.benefit != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'فائدة: ${h.benefit!}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isBukhariTab ? gold : navy.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
