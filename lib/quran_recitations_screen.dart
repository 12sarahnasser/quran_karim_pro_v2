import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

enum RecitationMode {
  murattal('ترتيل', 'قراءة متصلة مناسبة للورد اليومي والمراجعة'),
  mujawwad('تجويد', 'تلاوة مجودة بأحكام ومقامات بارزة'),
  memorization('للحفظ', 'تلاوة هادئة مع تكرار تلقائي لتثبيت الحفظ');

  final String label;
  final String subtitle;
  const RecitationMode(this.label, this.subtitle);
}

class ReciterOption {
  final String id;
  final String name;
  final String serverBaseUrl; // مثال: https://server8.mp3quran.net/afs/
  final Set<RecitationMode> modes;

  const ReciterOption({
    required this.id,
    required this.name,
    required this.serverBaseUrl,
    required this.modes,
  });

  String surahUrl(int surahNumber) {
    final code = surahNumber.toString().padLeft(3, '0');
    final base =
    serverBaseUrl.endsWith('/') ? serverBaseUrl : '$serverBaseUrl/';
    return '$base$code.mp3';
  }
}

const List<ReciterOption> kReciters = [
  ReciterOption(
    id: 'mishary',
    name: 'مشاري راشد العفاسي',
    serverBaseUrl: 'https://server8.mp3quran.net/afs/',
    modes: {RecitationMode.murattal, RecitationMode.memorization},
  ),
  ReciterOption(
    id: 'husary',
    name: 'محمود خليل الحصري',
    serverBaseUrl: 'https://server13.mp3quran.net/husr/',
    modes: {RecitationMode.murattal, RecitationMode.memorization},
  ),
  ReciterOption(
    id: 'husary_mujawwad',
    name: 'الحصري (مجود)',
    serverBaseUrl: 'https://server13.mp3quran.net/husr_mjwd/',
    modes: {RecitationMode.mujawwad},
  ),
  ReciterOption(
    id: 'minshawi',
    name: 'محمد صديق المنشاوي',
    serverBaseUrl: 'https://server10.mp3quran.net/minsh/',
    modes: {RecitationMode.murattal, RecitationMode.memorization},
  ),
  ReciterOption(
    id: 'minshawi_mujawwad',
    name: 'المنشاوي (مجود)',
    serverBaseUrl: 'https://server10.mp3quran.net/basit_mjwd/',
    modes: {RecitationMode.murattal, RecitationMode.mujawwad},
  ),
  ReciterOption(
    id: 'abdulbasit_mujawwad',
    name: 'عبد الباسط عبد الصمد (مجود)',
    serverBaseUrl: 'https://server7.mp3quran.net/basit/',
    modes: {RecitationMode.mujawwad, RecitationMode.murattal},
  ),
  ReciterOption(
    id: 'dosari',
    name: 'ياسر الدوسري',
    serverBaseUrl: 'https://server11.mp3quran.net/yasser/',
    modes: {RecitationMode.murattal},
  ),
];

class SurahItem {
  final int number;
  final String name;
  const SurahItem(this.number, this.name);
}

const List<SurahItem> kAllSurahs = [
  SurahItem(1, 'الفاتحة'), SurahItem(2, 'البقرة'), SurahItem(3, 'آل عمران'),
  SurahItem(4, 'النساء'), SurahItem(5, 'المائدة'), SurahItem(6, 'الأنعام'),
  SurahItem(7, 'الأعراف'), SurahItem(8, 'الأنفال'), SurahItem(9, 'التوبة'),
  SurahItem(10, 'يونس'), SurahItem(11, 'هود'), SurahItem(12, 'يوسف'),
  SurahItem(13, 'الرعد'), SurahItem(14, 'إبراهيم'), SurahItem(15, 'الحجر'),
  SurahItem(16, 'النحل'), SurahItem(17, 'الإسراء'), SurahItem(18, 'الكهف'),
  SurahItem(19, 'مريم'), SurahItem(20, 'طه'), SurahItem(21, 'الأنبياء'),
  SurahItem(22, 'الحج'), SurahItem(23, 'المؤمنون'), SurahItem(24, 'النور'),
  SurahItem(25, 'الفرقان'), SurahItem(26, 'الشعراء'), SurahItem(27, 'النمل'),
  SurahItem(28, 'القصص'), SurahItem(29, 'العنكبوت'), SurahItem(30, 'الروم'),
  SurahItem(31, 'لقمان'), SurahItem(32, 'السجدة'), SurahItem(33, 'الأحزاب'),
  SurahItem(34, 'سبأ'), SurahItem(35, 'فاطر'), SurahItem(36, 'يس'),
  SurahItem(37, 'الصافات'), SurahItem(38, 'ص'), SurahItem(39, 'الزمر'),
  SurahItem(40, 'غافر'), SurahItem(41, 'فصلت'), SurahItem(42, 'الشورى'),
  SurahItem(43, 'الزخرف'), SurahItem(44, 'الدخان'), SurahItem(45, 'الجاثية'),
  SurahItem(46, 'الأحقاف'), SurahItem(47, 'محمد'), SurahItem(48, 'الفتح'),
  SurahItem(49, 'الحجرات'), SurahItem(50, 'ق'), SurahItem(51, 'الذاريات'),
  SurahItem(52, 'الطور'), SurahItem(53, 'النجم'), SurahItem(54, 'القمر'),
  SurahItem(55, 'الرحمن'), SurahItem(56, 'الواقعة'), SurahItem(57, 'الحديد'),
  SurahItem(58, 'المجادلة'), SurahItem(59, 'الحشر'), SurahItem(60, 'الممتحنة'),
  SurahItem(61, 'الصف'), SurahItem(62, 'الجمعة'), SurahItem(63, 'المنافقون'),
  SurahItem(64, 'التغابن'), SurahItem(65, 'الطلاق'), SurahItem(66, 'التحريم'),
  SurahItem(67, 'الملك'), SurahItem(68, 'القلم'), SurahItem(69, 'الحاقة'),
  SurahItem(70, 'المعارج'), SurahItem(71, 'نوح'), SurahItem(72, 'الجن'),
  SurahItem(73, 'المزمل'), SurahItem(74, 'المدثر'), SurahItem(75, 'القيامة'),
  SurahItem(76, 'الإنسان'), SurahItem(77, 'المرسلات'), SurahItem(78, 'النبأ'),
  SurahItem(79, 'النازعات'), SurahItem(80, 'عبس'), SurahItem(81, 'التكوير'),
  SurahItem(82, 'الانفطار'), SurahItem(83, 'المطففين'), SurahItem(84, 'الانشقاق'),
  SurahItem(85, 'البروج'), SurahItem(86, 'الطارق'), SurahItem(87, 'الأعلى'),
  SurahItem(88, 'الغاشية'), SurahItem(89, 'الفجر'), SurahItem(90, 'البلد'),
  SurahItem(91, 'الشمس'), SurahItem(92, 'الليل'), SurahItem(93, 'الضحى'),
  SurahItem(94, 'الشرح'), SurahItem(95, 'التين'), SurahItem(96, 'العلق'),
  SurahItem(97, 'القدر'), SurahItem(98, 'البينة'), SurahItem(99, 'الزلزلة'),
  SurahItem(100, 'العاديات'), SurahItem(101, 'القارعة'), SurahItem(102, 'التكاثر'),
  SurahItem(103, 'العصر'), SurahItem(104, 'الهمزة'), SurahItem(105, 'الفيل'),
  SurahItem(106, 'قريش'), SurahItem(107, 'الماعون'), SurahItem(108, 'الكوثر'),
  SurahItem(109, 'الكافرون'), SurahItem(110, 'النصر'), SurahItem(111, 'المسد'),
  SurahItem(112, 'الإخلاص'), SurahItem(113, 'الفلق'), SurahItem(114, 'الناس'),
];

class QuranRecitationsScreen extends StatefulWidget {
  const QuranRecitationsScreen({super.key});

  @override
  State<QuranRecitationsScreen> createState() => _QuranRecitationsScreenState();
}

class _QuranRecitationsScreenState extends State<QuranRecitationsScreen> {
  static const Color navy = Color(0xFF1F3044);
  static const Color gold = Color(0xFFB88B4A);
  static const Color softGold = Color(0xFFF3DFB3);
  static const Color paper = Color(0xFFFFFEFA);
  static const Color bg = Color(0xFFF7F4EC);

  // روابط مبدئية — عدّلها للروابط الفعلية عند النشر
  static const String _webAppUrl = 'https://your-domain.com';
  static const String _androidAppUrl =
      'https://play.google.com/store/apps/details?id=com.example.quran_karim_pro';
  static const String _iosAppUrl = 'https://apps.apple.com/app/id000000000';

  final AudioPlayer _player = AudioPlayer();

  RecitationMode _mode = RecitationMode.murattal;
  late ReciterOption _selectedReciter;
  SurahItem _selectedSurah = kAllSurahs.first;

  int _repeatTarget = 1; // في وضع الحفظ يبدأ بـ 3 مرات تلقائياً
  int _completedRepeats = 0;
  String _search = '';
  String? _error;

  // كاش اختياري لروابط mp3quran.net لو حبيت تزامن السيرفرات تلقائياً
  Map<String, String> _remoteServers = const {};

  @override
  void initState() {
    super.initState();
    _selectedReciter = _filteredReciters().first;
    _syncMp3QuranServers();

    _player.playerStateStream.listen((state) async {
      if (state.processingState == ProcessingState.completed) {
        _completedRepeats++;
        if (_completedRepeats < _repeatTarget) {
          await _player.seek(Duration.zero);
          await _player.play();
        } else {
          if (mounted) setState(() => _completedRepeats = 0);
        }
      }
    });
  }

  Future<void> _syncMp3QuranServers() async {
    try {
      final res = await http
          .get(Uri.parse('https://www.mp3quran.net/api/v3/reciters?language=ar'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return;
      final jsonMap = jsonDecode(res.body);
      final reciters = jsonMap['reciters'];
      if (reciters is! List) return;

      final map = <String, String>{};
      for (final r in reciters) {
        if (r is! Map) continue;
        final name = (r['name'] ?? '').toString();
        final moshaf = r['moshaf'];
        if (moshaf is List && moshaf.isNotEmpty) {
          final server = (moshaf.first['server'] ?? '').toString();
          if (name.isNotEmpty && server.isNotEmpty) {
            map[name] = server;
          }
        }
      }
      if (mounted && map.isNotEmpty) {
        setState(() => _remoteServers = map);
      }
    } catch (_) {}
  }

  List<ReciterOption> _filteredReciters() {
    final list = kReciters.where((r) => r.modes.contains(_mode)).toList();
    return list.isNotEmpty ? list : kReciters;
  }

  String _resolveUrl(ReciterOption reciter, int surahNumber) {
    final matchedKey = _remoteServers.keys.firstWhere(
          (k) =>
      reciter.name.contains(k.split(' ').first) &&
          k.contains(reciter.name.split(' ').last),
      orElse: () => '',
    );
    if (matchedKey.isNotEmpty) {
      final base = _remoteServers[matchedKey]!;
      final code = surahNumber.toString().padLeft(3, '0');
      return base.endsWith('/') ? '$base$code.mp3' : '$base/$code.mp3';
    }
    return reciter.surahUrl(surahNumber);
  }

  Future<void> _playSurah(SurahItem surah) async {
    setState(() {
      _selectedSurah = surah;
      _completedRepeats = 0;
      _error = null;
    });
    try {
      final url = _resolveUrl(_selectedReciter, surah.number);
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      if (mounted) {
        setState(
              () => _error =
          'تعذر تشغيل التلاوة: تحقق من الاتصال أو جرّب قارئاً آخر.',
        );
      }
    }
  }

  Future<void> _shareApp() async {
    final message = 'تطبيق القرآن الكريم - وِرد وأذان\n'
        'الموقع الإلكتروني: $_webAppUrl\n'
        'أندرويد: $_androidAppUrl\n'
        'آيفون: $_iosAppUrl';

    if (kIsWeb) {
      try {
        await Share.share(message, subject: 'تطبيق القرآن الكريم');
        return;
      } catch (_) {
        await Clipboard.setData(ClipboardData(text: message));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم نسخ رابط التطبيق والموقع')),
        );
        return;
      }
    }

    await Share.share(message, subject: 'تطبيق القرآن الكريم');
  }

  void _onModeChanged(RecitationMode mode) {
    final reciters = kReciters.where((r) => r.modes.contains(mode)).toList();
    setState(() {
      _mode = mode;
      _repeatTarget = mode == RecitationMode.memorization ? 3 : 1;
      _completedRepeats = 0;
      if (reciters.isNotEmpty && !reciters.contains(_selectedReciter)) {
        _selectedReciter = reciters.first;
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _formatDuration(Duration? d) {
    if (d == null) return '00:00';
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final reciters = _filteredReciters();
    final filteredSurahs = kAllSurahs.where((s) {
      final q = _search.trim();
      if (q.isEmpty) return true;
      return s.name.contains(q) || s.number.toString() == q;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: softGold,
          title: const Text('التلاوات والأصوات'),
          actions: [
            IconButton(
              tooltip: 'مشاركة التطبيق',
              icon: const Icon(Icons.share),
              onPressed: _shareApp,
            ),
          ],
        ),
        body: Column(
          children: [
            // 1. اختيار نوع التلاوة: ترتيل / تجويد / للحفظ
            Container(
              color: paper,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'اختر نوع التلاوة',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: navy,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<RecitationMode>(
                    segments: RecitationMode.values
                        .map(
                          (m) => ButtonSegment<RecitationMode>(
                        value: m,
                        label: Text(m.label),
                      ),
                    )
                        .toList(),
                    selected: {_mode},
                    onSelectionChanged: (set) => _onModeChanged(set.first),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                            ? navy
                            : Colors.transparent,
                      ),
                      foregroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                            ? softGold
                            : navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _mode.subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: navy.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 2. اختيار الشيخ
                  DropdownButtonFormField<ReciterOption>(
                    value: reciters.contains(_selectedReciter)
                        ? _selectedReciter
                        : reciters.first,
                    decoration: InputDecoration(
                      labelText: 'الشيخ / القارئ',
                      filled: true,
                      fillColor: bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: gold),
                      ),
                    ),
                    items: reciters
                        .map(
                          (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r.name),
                      ),
                    )
                        .toList(),
                    onChanged: (r) {
                      if (r == null) return;
                      setState(() => _selectedReciter = r);
                    },
                  ),

                  // خيارات إضافية لوضع الحفظ
                  if (_mode == RecitationMode.memorization) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text(
                          'تكرار السورة للحفظ:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),
                        const SizedBox(width: 10),
                        for (final count in [3, 5, 7])
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              label: Text('$count×'),
                              selected: _repeatTarget == count,
                              selectedColor: navy,
                              labelStyle: TextStyle(
                                color: _repeatTarget == count ? softGold : navy,
                              ),
                              onSelected: (_) => setState(() {
                                _repeatTarget = count;
                                _completedRepeats = 0;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // بحث السور
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'ابحث عن سورة (الاسم أو الرقم)...',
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

            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),

            // 3. قائمة السور
            Expanded(
              child: ListView.separated(
                itemCount: filteredSurahs.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final s = filteredSurahs[i];
                  final isCurrent = s.number == _selectedSurah.number;
                  return ListTile(
                    tileColor: isCurrent ? gold.withValues(alpha: 0.14) : paper,
                    leading: CircleAvatar(
                      backgroundColor: navy,
                      foregroundColor: softGold,
                      child: Text(
                        '${s.number}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    title: Text(
                      'سورة ${s.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: navy,
                      ),
                    ),
                    subtitle: Text('${_selectedReciter.name} • ${_mode.label}'),
                    trailing: IconButton(
                      icon: Icon(
                        isCurrent && _player.playing
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_fill,
                        color: navy,
                        size: 32,
                      ),
                      onPressed: () {
                        if (isCurrent && _player.playing) {
                          _player.pause();
                        } else {
                          _playSurah(s);
                        }
                      },
                    ),
                    onTap: () => _playSurah(s),
                  );
                },
              ),
            ),

            // 4. مشغل سفلي
            StreamBuilder<Duration>(
              stream: _player.positionStream,
              builder: (_, posSnap) {
                final pos = posSnap.data ?? Duration.zero;
                final dur = _player.duration ?? Duration.zero;
                final maxMs = dur.inMilliseconds > 0
                    ? dur.inMilliseconds.toDouble()
                    : 1.0;
                final valMs =
                pos.inMilliseconds.clamp(0, dur.inMilliseconds).toDouble();

                return Container(
                  color: navy,
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'سورة ${_selectedSurah.name} • ${_selectedReciter.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: softGold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (_repeatTarget > 1)
                              Text(
                                'تكرار ${_completedRepeats + 1}/$_repeatTarget',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        Slider(
                          value: valMs,
                          max: maxMs,
                          activeColor: softGold,
                          inactiveColor: Colors.white24,
                          onChanged: (v) =>
                              _player.seek(Duration(milliseconds: v.round())),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_formatDuration(pos)} / ${_formatDuration(dur)}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            StreamBuilder<PlayerState>(
                              stream: _player.playerStateStream,
                              builder: (_, st) {
                                final playing = st.data?.playing ?? false;
                                return IconButton(
                                  icon: Icon(
                                    playing
                                        ? Icons.pause_circle
                                        : Icons.play_circle,
                                    color: softGold,
                                    size: 40,
                                  ),
                                  onPressed: () {
                                    if (playing) {
                                      _player.pause();
                                    } else {
                                      _playSurah(_selectedSurah);
                                    }
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}