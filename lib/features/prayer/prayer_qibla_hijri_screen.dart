import 'dart:async';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:quran_karim_pro/kids/kids_wudu_prayer_screen.dart';
import 'package:quran_karim_pro/services/adhan_notification_service.dart';

class PrayerQiblaHijriScreen extends StatefulWidget {
  const PrayerQiblaHijriScreen({super.key});

  @override
  State<PrayerQiblaHijriScreen> createState() => _PrayerQiblaHijriScreenState();
}

class _PrayerQiblaHijriScreenState extends State<PrayerQiblaHijriScreen> {
  // ثيم كحلي + ذهبي
  static const _navy = Color(0xFF0B1F3A);
  static const _navyDark = Color(0xFF071426);
  static const _navyStrip = Color(0xFF132E52);
  static const _gold = Color(0xFFE7C778);
  static const _nextRowBg = Color(0xFFE8EEF6);

  static const double _kaabaLat = 21.4225;
  static const double _kaabaLng = 39.8262;

  static const _weekdaysAr = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const _monthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const _hijriMonthsAr = [
    'المحرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  late final Box _settingsBox;
  double? _lat;
  double? _lng;
  String _locationName = 'الجيزة / القاهرة';
  String _locationStatus = 'جاري تحديد الموقع...';
  bool _loadingLocation = false;
  bool _testingAdhan = false;

  int _dayOffset = 0; // تنقل < و > بين الأيام
  int _hijriOffsetDays = 0; // هامش الرؤية المحفوظ في Hive
  Timer? _ticker;
  DateTime _now = DateTime.now();

  final Map<String, bool> _prayerAlerts = {
    'الفجر': true,
    'الشروق': false,
    'الظهر': true,
    'العصر': true,
    'المغرب': true,
    'العشاء': true,
  };

  @override
  void initState() {
    super.initState();
    _settingsBox = Hive.box('settings_box');
    _hijriOffsetDays =
        (_settingsBox.get('hijri_offset_days', defaultValue: 0) as num).toInt();
    _locationName = _settingsBox
        .get('location_label', defaultValue: 'الجيزة / القاهرة')
        .toString();

    _lat = (_settingsBox.get('last_lat') as num?)?.toDouble();
    _lng = (_settingsBox.get('last_lng') as num?)?.toDouble();
    if (_lat != null && _lng != null) {
      _locationStatus = 'آخر موقع محفوظ';
    }

    for (final key in _prayerAlerts.keys) {
      final saved = _settingsBox.get('alert_$key');
      if (saved is bool) {
        _prayerAlerts[key] = saved;
      }
    }

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });

    _initAndSync();
  }

  Future<void> _initAndSync() async {
    await _fetchLocation();
    await _resyncAlerts();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _resyncAlerts() async {
    final todayPrayers = _computePrayerTimesForDate(DateTime.now());
    await AdhanNotificationService.instance.syncPrayerAlerts(
      settingsBox: _settingsBox,
      prayers: todayPrayers,
      alerts: _prayerAlerts,
    );
  }

  Future<void> _testAdhanNow() async {
    if (_testingAdhan) return;
    setState(() => _testingAdhan = true);
    try {
      await AdhanNotificationService.instance.showAdhanNow(
        id: 999,
        prayerName: 'تجريبي',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال إشعار الأذان التجريبي')),
      );
    } finally {
      if (mounted) {
        setState(() => _testingAdhan = false);
      }
    }
  }

  Future<void> _fetchLocation() async {
    setState(() => _loadingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _locationStatus = 'GPS متوقف';
          _loadingLocation = false;
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _locationStatus = 'إذن الموقع مرفوض';
          _loadingLocation = false;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 12),
      );

      await _settingsBox.put('last_lat', pos.latitude);
      await _settingsBox.put('last_lng', pos.longitude);

      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _locationStatus = 'GPS محدّث';
        _loadingLocation = false;
      });
      await _resyncAlerts();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locationStatus = _lat != null ? 'آخر موقع محفوظ' : 'تعذر تحديد الموقع';
        _loadingLocation = false;
      });
    }
  }

  List _computePrayerTimesForDate(DateTime date) {
    final lat = _lat ?? 30.0444; // الجيزة / القاهرة كـ fallback
    final lng = _lng ?? 31.2357;

    final coordinates = Coordinates(lat, lng);
    final params = CalculationMethod.egyptian.getParameters()
      ..madhab = Madhab.shafi;

    final dateComponents = DateComponents(date.year, date.month, date.day);
    final times = PrayerTimes(coordinates, dateComponents, params);

    String fmt(DateTime dt) {
      final local = dt.toLocal();
      final isAm = local.hour < 12;
      final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final hh = h12.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return '$hh:$mm ${isAm ? 'ص' : 'م'}';
    }

    return [
      {'name': 'الفجر', 'time': fmt(times.fajr), 'dateTime': times.fajr.toLocal()},
      {
        'name': 'الشروق',
        'time': fmt(times.sunrise),
        'dateTime': times.sunrise.toLocal(),
      },
      {
        'name': 'الظهر',
        'time': fmt(times.dhuhr),
        'dateTime': times.dhuhr.toLocal(),
      },
      {'name': 'العصر', 'time': fmt(times.asr), 'dateTime': times.asr.toLocal()},
      {
        'name': 'المغرب',
        'time': fmt(times.maghrib),
        'dateTime': times.maghrib.toLocal(),
      },
      {
        'name': 'العشاء',
        'time': fmt(times.isha),
        'dateTime': times.isha.toLocal(),
      },
    ];
  }

  ({String name, Duration remaining}) _nextPrayerInfo() {
    final todayTimes = _computePrayerTimesForDate(_now);

    for (final p in todayTimes) {
      final dt = p['dateTime'] as DateTime;
      if (dt.isAfter(_now)) {
        return (name: p['name'] as String, remaining: dt.difference(_now));
      }
    }

    final tomorrow = _now.add(const Duration(days: 1));
    final tomorrowFajr =
    _computePrayerTimesForDate(tomorrow).first['dateTime'] as DateTime;
    return (name: 'الفجر', remaining: tomorrowFajr.difference(_now));
  }

  // تحويل تقريبي للتاريخ الهجري (خوارزمية كويتية) مع هامش الرؤية
  ({int day, int month, int year}) _toHijri(DateTime date) {
    final adjusted = date.add(Duration(days: _hijriOffsetDays));
    final y = adjusted.year;
    final m = adjusted.month;
    final d = adjusted.day;

    int jd =
        ((1461 * (y + 4800 + (m - 14) ~/ 12)) ~/ 4) +
            ((367 * (m - 2 - 12 * ((m - 14) ~/ 12))) ~/ 12) -
            ((3 * ((y + 4900 + (m - 14) ~/ 12) ~/ 100)) ~/ 4) +
            d -
            32075;

    int l = jd - 1948440 + 10632;
    int n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    int j =
        ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
            (l ~/ 5670) * ((43 * l) ~/ 15238);
    l =
        l -
            ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
            (j ~/ 16) * ((15238 * j) ~/ 43) +
            29;
    final hMonth = (24 * l) ~/ 709;
    final hDay = l - (709 * hMonth) ~/ 24;
    final hYear = 30 * n + j - 30;

    return (day: hDay, month: hMonth.clamp(1, 12), year: hYear);
  }

  String _formatGregorianHeader(DateTime selectedDate) {
    final weekday = _weekdaysAr[selectedDate.weekday - 1];
    final month = _monthsAr[selectedDate.month - 1];
    final prefix = _dayOffset == 1
        ? 'غداً '
        : _dayOffset == -1
        ? 'أمس '
        : '';
    return '$prefix$weekday، ${selectedDate.day} $month';
  }

  double? _calculateQiblaBearing() {
    if (_lat == null || _lng == null) return null;
    final lat1 = _lat! * math.pi / 180;
    final lat2 = _kaabaLat * math.pi / 180;
    final dLng = (_kaabaLng - _lng!) * math.pi / 180;

    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
            math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  void _toggleAlert(String prayer) {
    final next = !(_prayerAlerts[prayer] ?? false);
    setState(() => _prayerAlerts[prayer] = next);
    _settingsBox.put('alert_$prayer', next);
    unawaited(_resyncAlerts());
  }

  void _openQiblaSheet() {
    final bearing = _calculateQiblaBearing();
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اتجاه القبلة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _navy, width: 3),
              ),
              child: bearing == null
                  ? const Icon(Icons.location_off, size: 54, color: Colors.grey)
                  : Transform.rotate(
                angle: bearing * math.pi / 180,
                child: const Icon(
                  Icons.navigation,
                  size: 72,
                  color: _navy,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              bearing == null
                  ? 'فعّل الموقع لحساب القبلة'
                  : '${bearing.toStringAsFixed(1)}° من الشمال الحقيقي',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _openHijriOffsetSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          void change(int delta) {
            final next = (_hijriOffsetDays + delta).clamp(-2, 2);
            _settingsBox.put('hijri_offset_days', next);
            setState(() => _hijriOffsetDays = next);
            setModalState(() {});
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'تعديل التقويم الهجري (هامش الرؤية)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'التعديل الحالي: ${_hijriOffsetDays >= 0 ? '+$_hijriOffsetDays' : '$_hijriOffsetDays'} يوم',
                  style: const TextStyle(color: _navy, fontSize: 16),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: () => change(-1),
                      child: const Text('-1'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () {
                        _settingsBox.put('hijri_offset_days', 0);
                        setState(() => _hijriOffsetDays = 0);
                        setModalState(() {});
                      },
                      child: const Text('افتراضي'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => change(1),
                      child: const Text('+1'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextInfo = _nextPrayerInfo();
    final rem = nextInfo.remaining;
    final hh = rem.inHours.toString().padLeft(2, '0');
    final mm = rem.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = rem.inSeconds.remainder(60).toString().padLeft(2, '0');

    final selectedDate = DateTime(
      _now.year,
      _now.month,
      _now.day,
    ).add(Duration(days: _dayOffset));
    final prayerList = _computePrayerTimesForDate(selectedDate);
    final hijri = _toHijri(selectedDate);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // الهيدر الكحلي + العدّاد التنازلي
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_navy, _navyDark],
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              bottom: 18,
              left: 14,
              right: 14,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: _openHijriOffsetSheet,
                      icon: const Icon(Icons.settings, color: _gold),
                      tooltip: 'ضبط التاريخ الهجري',
                    ),
                    IconButton(
                      onPressed: _openQiblaSheet,
                      icon: const Icon(Icons.explore, color: _gold),
                      tooltip: 'القبلة',
                    ),
                    IconButton(
                      onPressed: _testingAdhan ? null : _testAdhanNow,
                      icon: _testingAdhan
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _gold,
                        ),
                      )
                          : const Icon(Icons.volume_up, color: _gold),
                      tooltip: 'اختبار الأذان الآن',
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsWuduPrayerScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.child_care, color: _gold),
                      tooltip: 'تعليم الوضوء والصلاة للأطفال',
                    ),
                    IconButton(
                      onPressed: _loadingLocation ? null : _fetchLocation,
                      icon: _loadingLocation
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _gold,
                        ),
                      )
                          : const Icon(Icons.my_location, color: Colors.white70),
                      tooltip: _locationStatus,
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'مواقيت الصلاة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _locationName,
                          style: const TextStyle(color: _gold, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'باقي على أذان ${nextInfo.name}',
                  style: const TextStyle(color: Colors.white, fontSize: 17),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$hh:$mm',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      ss,
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // شريط التنقّل بين الأيام (ميلادي + هجري معاً)
          Container(
            color: _navyStrip,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _dayOffset--),
                  icon: const Icon(Icons.chevron_left, color: _gold, size: 30),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _openHijriOffsetSheet,
                    child: Column(
                      children: [
                        Text(
                          _formatGregorianHeader(selectedDate),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${hijri.day} ${_hijriMonthsAr[hijri.month - 1]} ${hijri.year}هـ',
                          style: const TextStyle(color: _gold, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _dayOffset++),
                  icon: const Icon(Icons.chevron_right, color: _gold, size: 30),
                ),
              ],
            ),
          ),

          // قائمة المواقيت وأجراس التنبيه
          Expanded(
            child: ListView.separated(
              itemCount: prayerList.length,
              separatorBuilder: (_, __) =>
              const Divider(height: 1, color: Color(0xFFECECEC)),
              itemBuilder: (context, index) {
                final item = prayerList[index];
                final name = item['name'] as String;
                final time = item['time'] as String;
                final isNext = _dayOffset == 0 && name == nextInfo.name;
                final enabled = _prayerAlerts[name] ?? false;

                return Container(
                  color: isNext ? _nextRowBg : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => _toggleAlert(name),
                        icon: Icon(
                          enabled
                              ? Icons.notifications_active
                              : Icons.notifications_none,
                          color: enabled ? _navy : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        time,
                        style: TextStyle(
                          color: isNext ? _navy : Colors.black87,
                          fontSize: 18,
                          fontWeight:
                          isNext ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        name,
                        style: TextStyle(
                          color: isNext ? _navy : Colors.black87,
                          fontSize: 19,
                          fontWeight:
                          isNext ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}