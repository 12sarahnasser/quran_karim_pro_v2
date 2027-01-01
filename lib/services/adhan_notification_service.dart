import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AdhanNotificationService {
  AdhanNotificationService._();
  static final AdhanNotificationService instance = AdhanNotificationService._();

  // غيّري الرقم (v3, v4...) كل ما تغيّري ملف الصوت عشان أندرويد يحدّث القناة
  static const String _channelId = 'adhan_channel_v2';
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
      } catch (_) {
        // يترك الافتراضي لو تعذر تحميل المنطقة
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

  Future<void> requestPermissions() async {
    if (kIsWeb) return;

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      await androidPlugin?.requestExactAlarmsPermission();
    } else if (Platform.isIOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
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
    await _plugin.show(
      id,
      'حان الآن موعد أذان $prayerName',
      body ?? 'حيّ على الصلاة، حيّ على الفلاح',
      _buildNotificationDetails(ongoing: ongoing),
      payload: 'prayer_$id',
    );
  }

  Future<void> scheduleAdhan({
    required int id,
    required String prayerName,
    required DateTime scheduledDateTime,
    String? body,
    bool ongoing = false,
  }) async {
    await init();

    final tz.TZDateTime tzTime = tz.TZDateTime.from(
      scheduledDateTime,
      tz.local,
    );

    if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) return;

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
  }

  Future<void> cancelAdhan(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAllAdhans() async {
    await _plugin.cancelAll();
  }
}