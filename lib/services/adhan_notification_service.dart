import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AdhanNotificationService {
  AdhanNotificationService._();
  static final AdhanNotificationService instance = AdhanNotificationService._();

  // غيّري الرقم (v3, v4...) كل ما تغيّري ملف الصوت عشان أندرويد يحدّث القناة
  static const String _channelId = 'adhan_channel_v3';
  static const String _channelName = 'إشعارات الأذان';
  static const String _channelDescription = 'تنبيهات مواقيت الصلاة والأذان';
  static const String _androidSoundName = 'adhan_mishary';
  static const String _iosSoundFile = 'adhan_mishary.caf';

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init({
    void Function(NotificationResponse response)? onNotificationTap,
    String? fallbackTimeZone = 'Africa/Cairo',
  }) async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    if (fallbackTimeZone != null) {
      try {
        tz.setLocalLocation(tz.getLocation(fallbackTimeZone));
      } catch (e) {
        debugPrint('Adhan TZ fallback error: $e');
      }
    }

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onNotificationTap,
    );

    await _createAndroidChannel();
    await requestPermissions();

    _isInitialized = true;
  }

  Future<void> _createAndroidChannel() async {
    if (kIsWeb || !Platform.isAndroid) return;

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(_androidSoundName),
      enableVibration: true,
      showBadge: true,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(channel);
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return true;

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      final notifGranted =
          await androidPlugin?.requestNotificationsPermission() ?? false;
      final exactGranted =
          await androidPlugin?.requestExactAlarmsPermission() ?? false;

      debugPrint(
        'Adhan permissions -> notifications: $notifGranted, exactAlarms: $exactGranted',
      );
      return notifGranted;
    } else if (Platform.isIOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      ) ??
          false;
      return granted;
    }
    return true;
  }

  NotificationDetails _buildNotificationDetails({
    bool ongoing = false,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound(_androidSoundName),
        enableVibration: true,
        ongoing: ongoing,
        autoCancel: !ongoing,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        sound: _iosSoundFile,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  Future<void> showAdhanNow({
    required int id,
    required String prayerName,
    String? body,
    bool ongoing = false,
  }) async {
    await init();
    try {
      await _plugin.show(
        id,
        'حان الآن موعد أذان $prayerName',
        body ?? 'حيّ على الصلاة، حيّ على الفلاح',
        _buildNotificationDetails(ongoing: ongoing),
        payload: 'prayer_$id',
      );
    } catch (e) {
      debugPrint('Adhan showAdhanNow error: $e');
    }
  }

  Future<bool> scheduleAdhan({
    required int id,
    required String prayerName,
    required DateTime scheduledDateTime,
    String? body,
    bool ongoing = false,
  }) async {
    await init();

    final now = tz.TZDateTime.now(tz.local);
    final tz.TZDateTime tzTime = tz.TZDateTime(
      tz.local,
      scheduledDateTime.year,
      scheduledDateTime.month,
      scheduledDateTime.day,
      scheduledDateTime.hour,
      scheduledDateTime.minute,
      scheduledDateTime.second,
    );

    if (!tzTime.isAfter(now)) {
      debugPrint(
        'Adhan skipped ($prayerName): scheduled $tzTime is not after now $now',
      );
      return false;
    }

    try {
      await _plugin.zonedSchedule(
        id,
        'حان الآن موعد أذان $prayerName',
        body ?? 'حيّ على الصلاة، حيّ على الفلاح',
        tzTime,
        _buildNotificationDetails(ongoing: ongoing),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'prayer_$id',
      );
      debugPrint('Adhan scheduled ($prayerName) at $tzTime [id=$id]');
      return true;
    } catch (e) {
      debugPrint('Adhan scheduleAdhan error ($prayerName): $e');
      return false;
    }
  }

  Future<void> syncPrayerAlerts({
    required dynamic settingsBox,
    required List prayers,
    required Map<String, bool> alerts,
  }) async {
    for (final item in prayers) {
      final name = item['name'] as String;
      final dt = item['dateTime'] as DateTime;
      final enabled = alerts[name] ?? false;
      final id = name.hashCode.abs() % 100000;
      await cancelAdhan(id);
      if (enabled) {
        await scheduleAdhan(
          id: id,
          prayerName: name,
          scheduledDateTime: dt,
        );
      }
    }
    await pendingCount();
  }

  Future<int> pendingCount() async {
    final pending = await _plugin.pendingNotificationRequests();
    debugPrint('Pending notifications count: ${pending.length}');
    for (final item in pending) {
      debugPrint('Pending -> id=${item.id}, title=${item.title}');
    }
    return pending.length;
  }

  Future<void> cancelAdhan(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAllAdhans() async {
    await _plugin.cancelAll();
  }
}
