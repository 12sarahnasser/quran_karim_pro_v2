import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';

class WirdScreen extends StatefulWidget {
  const WirdScreen({
    super.key,
    this.onContinueReading,
    this.onOpenMushafPage,
  });

  final VoidCallback? onContinueReading;
  final ValueChanged<int>? onOpenMushafPage;

  @override
  State<WirdScreen> createState() => _WirdScreenState();
}

class _WirdScreenState extends State<WirdScreen> {
  static const int _totalCatalog = 2;
  static const int _totalWirds = 30;

  late final Box _box;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _box = Hive.box('wird_box');
    if (_box.get('khatma_start_date') == null) {
      final now = DateTime.now();
      _box.put(
        'khatma_start_date',
        DateTime(now.year, now.month, now.day).toIso8601String(),
      );
    }
    _isBookmarked = _box.get('wird_bookmarked', defaultValue: false) == true;
  }

  Map<String, String> _wirdAt(int index) {
    if (index % _totalCatalog == 0) {
      return const {
        'juz': 'الجزء الأول',
        'quote': 'الم ۚ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ',
        'fromSurah': 'سورة الفاتحة - آية 1',
        'fromPage': '1',
        'toSurah': 'إلى سورة البقرة - آية 141',
        'toPage': '21',
      };
    }
    return const {
      'juz': 'الجزء الثاني',
      'quote': 'سَيَقُولُ السُّفَهَاءُ مِنَ النَّاسِ',
      'fromSurah': 'سورة البقرة - آية 142',
      'fromPage': '22',
      'toSurah': 'إلى سورة البقرة - آية 252',
      'toPage': '41',
    };
  }

  int get _completed => (_box.get('completed_wirds') as int?) ?? 0;
  int get _currentIndex => (_box.get('wird_index') as int?) ?? 0;

  DateTime get _startDate {
    final raw = _box.get('khatma_start_date') as String?;
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    final now = DateTime.now();
    return parsed ?? DateTime(now.year, now.month, now.day);
  }

  int get _daysBehind {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final elapsedDays = today.difference(start).inDays;
    if (elapsedDays <= 0) return 0;

    final expectedCompleted = (elapsedDays / 3.5).floor();
    final diff = expectedCompleted - _completed;
    return diff > 0 ? diff : 0;
  }

  void _showInAppDelayWarning() {
    if (!mounted || _daysBehind <= 0) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('أنت متأخر عن ختمتك بـ $_daysBehind يوماً'),
        backgroundColor: const Color(0xFF9E2A2B),
      ),
    );
  }

  Future<void> _continueReadingWird() async {
    final wird = _wirdAt(_currentIndex);
    final savedPage = _box.get('last_wird_page') as int?;
    final startPage = int.tryParse(wird['fromPage'] ?? '1') ?? 1;
    final targetPage =
    (savedPage != null && savedPage > 0) ? savedPage : startPage;

    await _box.put('last_wird_page', targetPage);

    if (!mounted) return;
    widget.onOpenMushafPage?.call(targetPage);
    widget.onContinueReading?.call();
  }

  Future<void> _completeCurrentWird() async {
    final nextCompleted = (_completed + 1).clamp(0, _totalWirds);
    final nextIndex = (_currentIndex + 1) % _totalCatalog;
    final nextWird = _wirdAt(nextIndex);
    final nextStartPage = int.tryParse(nextWird['fromPage'] ?? '1') ?? 1;

    await _box.put('completed_wirds', nextCompleted);
    await _box.put('wird_index', nextIndex);
    await _box.put('last_wird_page', nextStartPage);
    if (!mounted) return;
    setState(() {});
    _showInAppDelayWarning();
  }

  Future<void> _resetKhatma() async {
    final now = DateTime.now();
    await _box.put('completed_wirds', 0);
    await _box.put('wird_index', 0);
    await _box.put('last_wird_page', 1);
    await _box.put(
      'khatma_start_date',
      DateTime(now.year, now.month, now.day).toIso8601String(),
    );
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إعادة ضبط الختمة')),
    );
  }

  Future<void> _toggleBookmark() async {
    final wird = _wirdAt(_currentIndex);
    final page = int.tryParse(wird['fromPage'] ?? '1') ?? 1;
    final next = !_isBookmarked;

    await _box.put('wird_bookmarked', next);
    await _box.put('wird_bookmarked_index', _currentIndex);
    await _box.put('wird_bookmarked_page', page);

    if (!mounted) return;
    setState(() => _isBookmarked = next);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          next
              ? 'تم حفظ الوِرد في العلامات المرجعية (صفحة $page)'
              : 'تمت إزالة العلامة المرجعية',
        ),
      ),
    );
  }

  Future<void> _shareWird() async {
    final wird = _wirdAt(_currentIndex);
    final title = wird['juz'] ?? 'الجزء الأول';
    final page = wird['fromPage'] ?? '1';
    final quote = wird['quote'] ?? '';
    final text = 'وِرد اليوم - $title (صفحة $page)\n$quote';

    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نسخ نص الوِرد للمشاركة')),
      );
      return;
    }

    await Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0F4C5C);
    const accent = Color(0xFFE09F3E);
    const bg = Color(0xFFF2F6F7);

    final wird = _wirdAt(_currentIndex);
    final remaining = (_totalWirds - _completed).clamp(0, _totalWirds);
    final progress = (_completed / _totalWirds).clamp(0.0, 1.0);
    final behind = _daysBehind;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          title: const Text('ورد اليوم'),
          actions: [
            IconButton(
              tooltip: 'مشاركة الورد',
              icon: const Icon(Icons.share_outlined),
              onPressed: _shareWird,
            ),
            IconButton(
              tooltip: _isBookmarked ? 'إزالة العلامة' : 'حفظ كعلامة مرجعية',
              icon: Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border),
              onPressed: _toggleBookmark,
            ),
            IconButton(
              tooltip: 'إعادة ضبط الختمة',
              icon: const Icon(Icons.refresh),
              onPressed: _resetKhatma,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFD8E2E6)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'بداية الورد',
                            style: TextStyle(color: Colors.black54),
                          ),
                          Text(
                            wird['juz'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Text(
                        wird['quote'] ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(wird['fromSurah'] ?? ''),
                          Text('صفحة ${wird['fromPage'] ?? ''}'),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(wird['toSurah'] ?? ''),
                          Text('صفحة ${wird['toPage'] ?? ''}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _continueReadingWird,
                      child: const Text('تابع قراءة الورد'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: const Color(0xFF1E1E1E),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _completeCurrentWird,
                      child: const Text('أتممت القراءة >'),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'الختمة الحالية',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (behind > 0)
                    Row(
                      children: [
                        Text(
                          'متأخر بـ $behind يوم',
                          style: const TextStyle(color: Color(0xFF9E2A2B)),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFF9E2A2B),
                          size: 18,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: primary,
                backgroundColor: const Color(0xFFD8E2E6),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الأوراد السابقة : $_completed'),
                  Text('الأوراد القادمة : $remaining'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}