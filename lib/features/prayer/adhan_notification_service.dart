import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class AdhanNotificationService {
  AdhanNotificationService._();
  static final AdhanNotificationService instance = AdhanNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    } catch (_) {}

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
    );

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestExactAlarmsPermission();
    }

    _initialized = true;
  }

  /// [prayers] هي نفس القائمة الناتجة من `_computePrayerTimesForDate`
  /// كل عنصر فيه: `'name'` (String) و `'dateTime'` (DateTime)
  Future<void> syncPrayerAlerts({
    required Box settingsBox,
    required List prayers,
    required Map<String, bool> alerts,
  }) async {
    if (kIsWeb) return;
    await init();

    final now = DateTime.now();

    for (var i = 0; i < prayers.length; i++) {
      final item = prayers[i];
      final name = item['name'] as String;
      final dt = item['dateTime'] as DateTime;
      final notifId = 1000 + i;

      final enabled = (settingsBox.get(
        'alert_$name',
        defaultValue: alerts[name] ?? false,
      ) as bool);

      await _plugin.cancel(notifId);

      if (!enabled || !dt.isAfter(now)) continue;

      final scheduled = tz.TZDateTime.from(dt, tz.local);
      final isSunrise = name == 'الشروق';

      final androidDetails = AndroidNotificationDetails(
        isSunrise ? 'sunrise_channel' : 'adhan_channel',
        isSunrise ? 'تنبيه الشروق' : 'أذان الصلاة',
        channelDescription: 'تنبيهات مواقيت الصلاة والأذان',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        // لو أضفت ملف صوتي في android/app/src/main/res/raw/adhan.mp3 فعّل السطر التالي:
        // sound: isSunrise ? null : const RawResourceAndroidNotificationSound('adhan'),
      );

      await _plugin.zonedSchedule(
        notifId,
        isSunrise ? 'وقت الشروق' : 'حان الآن موعد أذان $name',
        isSunrise
            ? 'انتهى وقت الفجر وبدأ الشروق'
            : 'حيّ على الصلاة — المذهب الشافعي',
        scheduled,
        NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(presentSound: true),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> playTestAdhan() async {
    if (kIsWeb) return;
    await init();

    const androidDetails = AndroidNotificationDetails(
      'adhan_channel',
      'أذان الصلاة',
      channelDescription: 'تنبيهات مواقيت الصلاة والأذان',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    await _plugin.show(
      9999,
      'تجربة الأذان',
      'الله أكبر، الله أكبر — تنبيه تجريبي',
      const NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(presentSound: true),
      ),
    );
  }
}