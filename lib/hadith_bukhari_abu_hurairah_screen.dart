import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class HadithItem {
  final String id;
  final String topic;
  final String narrator;
  final String source;
  final String text;
  final String? benefit;

  const HadithItem({
    required this.id,
    required this.topic,
    required this.narrator,
    required this.source,
    required this.text,
    this.benefit,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'topic': topic,
    'narrator': narrator,
    'source': source,
    'text': text,
    'benefit': benefit,
  };

  factory HadithItem.fromJson(Map<String, dynamic> json) => HadithItem(
    id: (json['id'] ?? '').toString(),
    topic: (json['topic'] ?? 'عام').toString(),
    narrator: (json['narrator'] ?? 'أبو هريرة رضي الله عنه').toString(),
    source: (json['source'] ?? 'صحيح البخاري').toString(),
    text: (json['text'] ?? '').toString(),
    benefit: json['benefit']?.toString(),
  );
}

const List<HadithItem> kBukhariAbuHurairahHadiths = [
  HadithItem(
    id: 'bh_1',
    topic: 'الذكر والفضل',
    narrator: 'أبو هريرة رضي الله عنه',
    source: 'صحيح البخاري',
    text: 'كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ، حَبِيبَتَانِ إِلَى الرَّحْمَنِ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
    benefit: 'من أيسر أذكار اليوم والليلة وأعظمها أجراً.',
  ),
  HadithItem(
    id: 'bh_2',
    topic: 'الإيمان والأخلاق',
    narrator: 'أبو هريرة رضي الله عنه',
    source: 'صحيح البخاري',
    text: 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْراً أَوْ لِيَصْمُتْ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيُكْرِمْ جَارَهُ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيُكْرِمْ ضَيْفَهُ.',
    benefit: 'جامع لآداب اللسان وحقوق الجار والضيف.',
  ),
  HadithItem(
    id: 'bh_3',
    topic: 'العلم والعمل',
    narrator: 'أبو هريرة رضي الله عنه',
    source: 'صحيح البخاري',
    text: 'مَا مِنْ يَوْمٍ يُصْبِحُ الْعِبَادُ فِيهِ إِلَّا مَلَكَانِ يَنْزِلَانِ، فَيَقُولُ أَحَدُهُمَا: اللَّهُمَّ أَعْطِ مُنْفِقاً خَلَفاً، وَيَقُولُ الْآخَرُ: اللَّهُمَّ أَعْطِ مُمْسِكاً تَلَفاً.',
    benefit: 'حثّ على الإنفاق والصدقة في سبيل الله.',
  ),
  HadithItem(
    id: 'bh_4',
    topic: 'الذكر والفضل',
    narrator: 'أبو هريرة رضي الله عنه',
    source: 'صحيح البخاري',
    text: 'أَقْرَبُ مَا يَكُونُ الْعَبْدُ مِنْ رَبِّهِ وَهُوَ سَاجِدٌ، فَأَكْثِرُوا الدُّعَاءَ.',
    benefit: 'بيان شرف السجود ومناسبة الإكثار فيه من الدعاء.',
  ),
  HadithItem(
    id: 'bh_5',
    topic: 'الإيمان والأخلاق',
    narrator: 'أبو هريرة رضي الله عنه',
    source: 'صحيح الباري',
    text: 'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ.',
    benefit: 'القوة الحقيقية في ضبط النفس وكظم الغيظ.',
  ),
];

class HadithBukhariAbuHurairahScreen extends StatefulWidget {
  const HadithBukhariAbuHurairahScreen({super.key});

  @override
  State<HadithBukhariAbuHurairahScreen> createState() =>
      _HadithBukhariAbuHurairahScreenState();
}

class _HadithBukhariAbuHurairahScreenState
    extends State<HadithBukhariAbuHurairahScreen> {
  static const Color navy = Color(0xFF1F3044);
  static const Color gold = Color(0xFFB88B4A);
  static const Color softGold = Color(0xFFF3DFB3);
  static const Color paper = Color(0xFFFFFEFA);
  static const Color bg = Color(0xFFF7F4EC);

  String _search = '';
  String _selectedTopic = 'الكل';
  bool _favoritesOnly = false;
  bool _syncing = false;

  Box<dynamic>? _box;
  Set<String> _favorites = <String>{};
  List<HadithItem> _hadiths = List<HadithItem>.from(kBukhariAbuHurairahHadiths);

  static const List<String> _topics = [
    'الكل',
    'الذكر والفضل',
    'الإيمان والأخلاق',
    'العلم والعمل',
  ];

  @override
  void initState() {
    super.initState();
    _initStorageAndSync();
  }

  Future<void> _initStorageAndSync() async {
    try {
      _box = Hive.isBoxOpen('quran_box')
          ? Hive.box<dynamic>('quran_box')
          : await Hive.openBox<dynamic>('quran_box');

      final savedFavs = _box?.get('fav_hadiths_bukhari_hr');
      if (savedFavs is List) {
        _favorites = savedFavs.map((e) => e.toString()).toSet();
      }

      final cachedList = _box?.get('cached_hadiths_bukhari_hr');
      if (cachedList is String) {
        final decoded = jsonDecode(cachedList);
        if (decoded is List && decoded.isNotEmpty) {
          _hadiths = decoded
              .whereType()
              .map((m) => HadithItem.fromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}

    await _syncRemoteHadiths();
  }

  Future<void> _syncRemoteHadiths() async {
    if (!mounted) return;
    setState(() => _syncing = true);
    try {
      // محاولة جلب أحاديث إضافية من مصدر عام مع الإبقاء على المرويات الصحيحة المدمجة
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
          final remote = <HadithItem>[];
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
              HadithItem(
                id: 'remote_${raw['id'] ?? remote.length}',
                topic: 'صحيح البخاري',
                narrator: 'أبو هريرة رضي الله عنه',
                source: 'صحيح البخاري',
                text: arText,
              ),
            );
          }
          if (remote.isNotEmpty) {
            final merged = <HadithItem>[
              ...kBukhariAbuHurairahHadiths,
              ...remote.where(
                    (r) => !kBukhariAbuHurairahHadiths.any((k) => k.text == r.text),
              ),
            ];
            await _box?.put(
              'cached_hadiths_bukhari_hr',
              jsonEncode(merged.map((e) => e.toJson()).toList()),
            );
            if (mounted) setState(() => _hadiths = merged);
          }
        }
      }
    } catch (_) {
      // يظل المحتوى المحلي الصحيح متاحاً بدون أي تعطل
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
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
      await _box?.put('fav_hadiths_bukhari_hr', _favorites.toList());
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _hadiths.where((h) {
      if (_favoritesOnly && !_favorites.contains(h.id)) return false;
      if (_selectedTopic != 'الكل' && h.topic != _selectedTopic) return false;
      final q = _search.trim();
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
          title: const Text('البخاري • مرويات أبي هريرة'),
          actions: [
            IconButton(
              tooltip: 'المفضلة فقط',
              icon: Icon(_favoritesOnly ? Icons.bookmark : Icons.bookmark_border),
              onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            ),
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
              onPressed: _syncing ? null : _syncRemoteHadiths,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'ابحث في أحاديث أبي هريرة في البخاري...',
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
              child: filtered.isEmpty
                  ? const Center(child: Text('لا توجد أحاديث مطابقة للبحث.'))
                  : ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final h = filtered[i];
                  final isFav = _favorites.contains(h.id);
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: navy,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  '${h.source} • ${h.topic}',
                                  style: const TextStyle(
                                    color: softGold,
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
                                      text: '${h.text}\n(${h.narrator} - ${h.source})',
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
                                onPressed: () => _toggleFavorite(h.id),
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
                          const SizedBox(height: 10),
                          Text(
                            'الراوي: ${h.narrator}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: navy.withValues(alpha: 0.8),
                            ),
                          ),
                          if (h.benefit != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'فائدة: ${h.benefit!}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: gold,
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
          ],
        ),
      ),
    );
  }
}
