import 'dart:io';
import 'package:android_intent_plus/android_intent.dart'; // لو بتفتح الإعدادات يدويًا
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> requestExactAlarmPermissionOnce() async {
  if (!Platform.isAndroid) return;

  final prefs = await SharedPreferences.getInstance();
  const key = 'exact_alarm_prompt_shown';

  // لو اتعرضت قبل كده، اخرج فورًا
  final alreadyShown = prefs.getBool(key) ?? false;
  if (alreadyShown) return;

  // تحقق أن النسخة Android 12 (API 31) أو أحدث
  final androidInfo = await DeviceInfoPlugin().androidInfo;
  if (androidInfo.version.sdkInt < 31) return;

  // سجّل إنها اتعرضت قبل فتح شاشة النظام (عشان ما تتكررش لو المستخدم رجع)
  await prefs.setBool(key, true);

  // استدعِ طلب الإذن من مكتبتك (مثال: flutter_local_notifications أو permission_handler)
  // أو افتح شاشة النظام:
  const intent = AndroidIntent(
    action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
  );
  await intent.launch();
}
