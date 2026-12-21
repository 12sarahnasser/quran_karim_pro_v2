import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AdhanNotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static const String _channelId = 'adhan_channel_v2';
  static const String _channelName = 'تنبيهات الأذان';
  static const String _soundName = 'adhan_madinah'; // android/app/src/main/res/raw/adhan_madinah.mp3

  static Future<void> init() async {
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _notifications.initialize(settings);

    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'إشعارات مواقيت الصلاة بصوت الأذان',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(_soundName),
      ),
    );
  }

  /// يُستدعى فقط عند الضغط على زر "تفعيل الأذان" (مش في initState)
  static Future<bool> requestExactAlarmPermissionIfNeeded() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;

    final granted = await androidPlugin.canScheduleExactNotifications();
    if (granted == true) return true;

    return await androidPlugin.requestExactAlarmsPermission() ?? false;
  }

  /// اختبار فوري لصوت الأذان والقناة
  static Future<void> playTestAdhan() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(_soundName),
      ),
    );

    await _notifications.show(
      999,
      'نُسك وذِكر — اختبار الأذان',
      'التحقق من عمل قناة الصوت والإشعارات',
      details,
    );
  }

  /// تحديد الموقع (أو fallback للقاهرة) وجدولة الصلوات الخمس
  static Future<void> scheduleTodayPrayersFromLocation({
    double fallbackLat = 30.0444,
    double fallbackLng = 31.2357,
  }) async {
    Coordinates coords;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (serviceEnabled &&
          (permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse)) {
        final pos = await Geolocator.getCurrentPosition();
        coords = Coordinates(pos.latitude, pos.longitude);
      } else {
        coords = Coordinates(fallbackLat, fallbackLng);
      }
    } catch (_) {
      coords = Coordinates(fallbackLat, fallbackLng);
    }

    final params = CalculationMethod.egyptian.getParameters();
    params.madhab = Madhab.shafi;

    final now = DateTime.now();
    final prayerTimes = PrayerTimes.today(coords, params);

    final prayers = <int, (String, DateTime)>{
      1: ('الفجر', prayerTimes.fajr),
      2: ('الظهر', prayerTimes.dhuhr),
      3: ('العصر', prayerTimes.asr),
      4: ('المغرب', prayerTimes.maghrib),
      5: ('العشاء', prayerTimes.isha),
    };

    for (final entry in prayers.entries) {
      final id = entry.key;
      final (name, time) = entry.value;

      await _notifications.cancel(id);
      if (time.isBefore(now)) continue;

      final scheduled = tz.TZDateTime.from(time, tz.local);

      await _notifications.zonedSchedule(
        id,
        'أذان $name',
        'حان الآن موعد صلاة $name',
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            sound: RawResourceAndroidNotificationSound(_soundName),
            category: AndroidNotificationCategory.alarm,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
