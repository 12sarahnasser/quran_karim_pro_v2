import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class WirdJuzInfo {
  final int juz;
  final String title;
  final String versePreview;
  final String startSurahAndAyah;
  final int startPage;
  final String endSurahAndAyah;
  final int endPage;

  const WirdJuzInfo({
    required this.juz,
    required this.title,
    required this.versePreview,
    required this.startSurahAndAyah,
    required this.startPage,
    required this.endSurahAndAyah,
    required this.endPage,
  });
}

class WirdController extends ChangeNotifier {
  WirdController._();
  static final WirdController instance = WirdController._();

  static const String _boxName = 'settings_box';
  static const String _juzKey = 'current_wird_juz';
  static const String _completedKey = 'khatma_completed';
  static const String _countKey = 'khatma_count';

  /// بيانات الأجزاء (مصحف المدينة - 604 صفحة)
  static const List<WirdJuzInfo> juzList = [
    WirdJuzInfo(
      juz: 1,
      title: 'الجزء الأول',
      versePreview: 'الم',
      startSurahAndAyah: 'سورة الفاتحة - آية 1',
      startPage: 1,
      endSurahAndAyah: 'سورة البقرة - آية 141',
      endPage: 21,
    ),
    WirdJuzInfo(
      juz: 2,
      title: 'الجزء الثاني',
      versePreview: 'سَيَقُولُ السُّفَهَاءُ مِنَ النَّاسِ',
      startSurahAndAyah: 'سورة البقرة - آية 142',
      startPage: 22,
      endSurahAndAyah: 'سورة البقرة - آية 252',
      endPage: 41,
    ),
    WirdJuzInfo(
      juz: 3,
      title: 'الجزء الثالث',
      versePreview: 'تِلْكَ الرُّسُلُ',
      startSurahAndAyah: 'سورة البقرة - آية 253',
      startPage: 42,
      endSurahAndAyah: 'سورة آل عمران - آية 92',
      endPage: 61,
    ),
    WirdJuzInfo(
      juz: 4,
      title: 'الجزء الرابع',
      versePreview: 'لَنْ تَنَالُوا الْبِرَّ',
      startSurahAndAyah: 'سورة آل عمران - آية 93',
      startPage: 62,
      endSurahAndAyah: 'سورة النساء - آية 23',
      endPage: 81,
    ),
    WirdJuzInfo(
      juz: 5,
      title: 'الجزء الخامس',
      versePreview: 'وَالْمُحْصَنَاتُ',
      startSurahAndAyah: 'سورة النساء - آية 24',
      startPage: 82,
      endSurahAndAyah: 'سورة النساء - آية 147',
      endPage: 101,
    ),
    WirdJuzInfo(
      juz: 6,
      title: 'الجزء السادس',
      versePreview: 'لَا يُحِبُّ اللَّهُ',
      startSurahAndAyah: 'سورة النساء - آية 148',
      startPage: 102,
      endSurahAndAyah: 'سورة المائدة - آية 81',
      endPage: 120,
    ),
    WirdJuzInfo(
      juz: 7,
      title: 'الجزء السابع',
      versePreview: 'وَإِذَا سَمِعُوا',
      startSurahAndAyah: 'سورة المائدة - آية 82',
      startPage: 121,
      endSurahAndAyah: 'سورة الأنعام - آية 110',
      endPage: 141,
    ),
    WirdJuzInfo(
      juz: 8,
      title: 'الجزء الثامن',
      versePreview: 'وَلَوْ أَنَّنَا',
      startSurahAndAyah: 'سورة الأنعام - آية 111',
      startPage: 142,
      endSurahAndAyah: 'سورة الأعراف - آية 87',
      endPage: 161,
    ),
    WirdJuzInfo(
      juz: 9,
      title: 'الجزء التاسع',
      versePreview: 'قَالَ الْمَلَأُ',
      startSurahAndAyah: 'سورة الأعراف - آية 88',
      startPage: 162,
      endSurahAndAyah: 'سورة الأنفال - آية 40',
      endPage: 181,
    ),
    WirdJuzInfo(
      juz: 10,
      title: 'الجزء العاشر',
      versePreview: 'وَاعْلَمُوا',
      startSurahAndAyah: 'سورة الأنفال - آية 41',
      startPage: 182,
      endSurahAndAyah: 'سورة التوبة - آية 92',
      endPage: 200,
    ),
    WirdJuzInfo(
      juz: 11,
      title: 'الجزء الحادي عشر',
      versePreview: 'يَعْتَذِرُونَ',
      startSurahAndAyah: 'سورة التوبة - آية 93',
      startPage: 201,
      endSurahAndAyah: 'سورة هود - آية 5',
      endPage: 221,
    ),
    WirdJuzInfo(
      juz: 12,
      title: 'الجزء الثاني عشر',
      versePreview: 'وَمَا مِنْ دَابَّةٍ',
      startSurahAndAyah: 'سورة هود - آية 6',
      startPage: 222,
      endSurahAndAyah: 'سورة يوسف - آية 52',
      endPage: 241,
    ),
    WirdJuzInfo(
      juz: 13,
      title: 'الجزء الثالث عشر',
      versePreview: 'وَمَا أُبَرِّئُ',
      startSurahAndAyah: 'سورة يوسف - آية 53',
      startPage: 242,
      endSurahAndAyah: 'سورة إبراهيم - آية 52',
      endPage: 261,
    ),
    WirdJuzInfo(
      juz: 14,
      title: 'الجزء الرابع عشر',
      versePreview: 'رُبَمَا',
      startSurahAndAyah: 'سورة الحجر - آية 1',
      startPage: 262,
      endSurahAndAyah: 'سورة النحل - آية 128',
      endPage: 281,
    ),
    WirdJuzInfo(
      juz: 15,
      title: 'الجزء الخامس عشر',
      versePreview: 'سُبْحَانَ الَّذِي',
      startSurahAndAyah: 'سورة الإسراء - آية 1',
      startPage: 282,
      endSurahAndAyah: 'سورة الكهف - آية 74',
      endPage: 301,
    ),
    WirdJuzInfo(
      juz: 16,
      title: 'الجزء السادس عشر',
      versePreview: 'قَالَ أَلَمْ',
      startSurahAndAyah: 'سورة الكهف - آية 75',
      startPage: 302,
      endSurahAndAyah: 'سورة طه - آية 135',
      endPage: 321,
    ),
    WirdJuzInfo(
      juz: 17,
      title: 'الجزء السابع عشر',
      versePreview: 'اقْتَرَبَ لِلنَّاسِ',
      startSurahAndAyah: 'سورة الأنبياء - آية 1',
      startPage: 322,
      endSurahAndAyah: 'سورة الحج - آية 78',
      endPage: 341,
    ),
    WirdJuzInfo(
      juz: 18,
      title: 'الجزء الثامن عشر',
      versePreview: 'قَدْ أَفْلَحَ',
      startSurahAndAyah: 'سورة المؤمنون - آية 1',
      startPage: 342,
      endSurahAndAyah: 'سورة الفرقان - آية 20',
      endPage: 361,
    ),
    WirdJuzInfo(
      juz: 19,
      title: 'الجزء التاسع عشر',
      versePreview: 'وَقَالَ الَّذِينَ لَا يَرْجُونَ',
      startSurahAndAyah: 'سورة الفرقان - آية 21',
      startPage: 362,
      endSurahAndAyah: 'سورة النمل - آية 55',
      endPage: 381,
    ),
    WirdJuzInfo(
      juz: 20,
      title: 'الجزء العشرين',
      versePreview: 'أَمَّنْ خَلَقَ',
      startSurahAndAyah: 'سورة النمل - آية 56',
      startPage: 382,
      endSurahAndAyah: 'سورة العنكبوت - آية 45',
      endPage: 401,
    ),
    WirdJuzInfo(
      juz: 21,
      title: 'الجزء الحادي والعشرون',
      versePreview: 'وَلَا تُجَادِلُوا',
      startSurahAndAyah: 'سورة العنكبوت - آية 46',
      startPage: 402,
      endSurahAndAyah: 'سورة الأحزاب - آية 30',
      endPage: 421,
    ),
    WirdJuzInfo(
      juz: 22,
      title: 'الجزء الثاني والعشرون',
      versePreview: 'وَمَنْ يَقْنُتْ',
      startSurahAndAyah: 'سورة الأحزاب - آية 31',
      startPage: 422,
      endSurahAndAyah: 'سورة يس - آية 27',
      endPage: 441,
    ),
    WirdJuzInfo(
      juz: 23,
      title: 'الجزء الثالث والعشرون',
      versePreview: 'وَمَا لِيَ',
      startSurahAndAyah: 'سورة يس - آية 28',
      startPage: 442,
      endSurahAndAyah: 'سورة الزمر - آية 31',
      endPage: 461,
    ),
    WirdJuzInfo(
      juz: 24,
      title: 'الجزء الرابع والعشرون',
      versePreview: 'فَمَنْ أَظْلَمُ',
      startSurahAndAyah: 'سورة الزمر - آية 32',
      startPage: 462,
      endSurahAndAyah: 'سورة فصلت - آية 46',
      endPage: 481,
    ),
    WirdJuzInfo(
      juz: 25,
      title: 'الجزء الخامس والعشرون',
      versePreview: 'إِلَيْهِ يُرَدُّ',
      startSurahAndAyah: 'سورة فصلت - آية 47',
      startPage: 482,
      endSurahAndAyah: 'سورة الجاثية - آية 37',
      endPage: 501,
    ),
    WirdJuzInfo(
      juz: 26,
      title: 'الجزء السادس والعشرون',
      versePreview: 'حم',
      startSurahAndAyah: 'سورة الأحقاف - آية 1',
      startPage: 502,
      endSurahAndAyah: 'سورة الذاريات - آية 30',
      endPage: 521,
    ),
    WirdJuzInfo(
      juz: 27,
      title: 'الجزء السابع والعشرون',
      versePreview: 'قَالَ فَمَا خَطْبُكُمْ',
      startSurahAndAyah: 'سورة الذاريات - آية 31',
      startPage: 522,
      endSurahAndAyah: 'سورة الحديد - آية 29',
      endPage: 541,
    ),
    WirdJuzInfo(
      juz: 28,
      title: 'الجزء الثامن والعشرون',
      versePreview: 'قَدْ سَمِعَ اللَّهُ',
      startSurahAndAyah: 'سورة المجادلة - آية 1',
      startPage: 542,
      endSurahAndAyah: 'سورة التحريم - آية 12',
      endPage: 561,
    ),
    WirdJuzInfo(
      juz: 29,
      title: 'الجزء التاسع والعشرون',
      versePreview: 'تَبَارَكَ الَّذِي',
      startSurahAndAyah: 'سورة الملك - آية 1',
      startPage: 562,
      endSurahAndAyah: 'سورة المرسلات - آية 50',
      endPage: 581,
    ),
    WirdJuzInfo(
      juz: 30,
      title: 'الجزء الثلاثون',
      versePreview: 'عَمَّ يَتَسَاءَلُونَ',
      startSurahAndAyah: 'سورة النبأ - آية 1',
      startPage: 582,
      endSurahAndAyah: 'سورة الناس - آية 6',
      endPage: 604,
    ),
  ];

  int _currentJuz = 1;
  bool _hasCompletedKhatma = false;
  int _khatmaCount = 0;

  int get currentJuz => _currentJuz;
  WirdJuzInfo get currentJuzInfo => juzList[_currentJuz - 1];
  bool get hasCompletedKhatma => _hasCompletedKhatma;
  int get khatmaCount => _khatmaCount;
  int get completedWirdsCount => _hasCompletedKhatma ? 30 : _currentJuz - 1;
  int get remainingWirdsCount => 30 - completedWirdsCount;

  Future<void> load() async {
    final box = Hive.isBoxOpen(_boxName)
        ? Hive.box(_boxName)
        : await Hive.openBox(_boxName);

    final saved = box.get(_juzKey, defaultValue: 1);
    final parsed = saved is int ? saved : int.tryParse('$saved') ?? 1;
    _currentJuz = parsed.clamp(1, 30);

    _hasCompletedKhatma = box.get(_completedKey, defaultValue: false) == true;
    final savedCount = box.get(_countKey, defaultValue: 0);
    _khatmaCount =
    savedCount is int ? savedCount : int.tryParse('$savedCount') ?? 0;

    notifyListeners();
  }

  Future<void> setJuz(int juz) async {
    _currentJuz = juz.clamp(1, 30);
    _hasCompletedKhatma = false;

    final box = Hive.isBoxOpen(_boxName)
        ? Hive.box(_boxName)
        : await Hive.openBox(_boxName);

    await box.put(_juzKey, _currentJuz);
    await box.put(_completedKey, false);
    notifyListeners();
  }

  Future<bool> completeCurrentJuz() async {
    final box = Hive.isBoxOpen(_boxName)
        ? Hive.box(_boxName)
        : await Hive.openBox(_boxName);

    if (_currentJuz < 30) {
      _currentJuz += 1;
      await box.put(_juzKey, _currentJuz);
      notifyListeners();
      return false;
    }

    // عند إتمام الجزء 30: نثبت على 30 ونفعّل حالة إتمام الختمة
    _currentJuz = 30;
    _hasCompletedKhatma = true;
    _khatmaCount += 1;

    await box.put(_juzKey, _currentJuz);
    await box.put(_completedKey, true);
    await box.put(_countKey, _khatmaCount);
    notifyListeners();
    return true;
  }

  Future<void> restartKhatma() async {
    final box = Hive.isBoxOpen(_boxName)
        ? Hive.box(_boxName)
        : await Hive.openBox(_boxName);

    _currentJuz = 1;
    _hasCompletedKhatma = false;

    await box.put(_juzKey, _currentJuz);
    await box.put(_completedKey, false);
    notifyListeners();
  }
}
