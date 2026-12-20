import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class AppShareService {
  static const String webUrl = 'https://your-domain.com';
  static const String androidUrl =
      'https://play.google.com/store/apps/details?id=com.example.quran_karim_pro';
  static const String iosUrl = 'https://apps.apple.com/app/id000000000';

  static String buildAppShareText({String? extraLine}) {
    final buffer = StringBuffer('تطبيق القرآن الكريم - وِرد وأذان\n');
    if (extraLine != null && extraLine.trim().isNotEmpty) {
      buffer.writeln(extraLine.trim());
    }
    buffer.writeln('الموقع الإلكتروني: $webUrl');
    buffer.writeln('أندرويد: $androidUrl');
    buffer.write('آيفون: $iosUrl');
    return buffer.toString();
  }

  static Future<void> shareApp(
      BuildContext context, {
        String? extraLine,
      }) async {
    final message = buildAppShareText(extraLine: extraLine);

    if (kIsWeb) {
      try {
        await Share.share(message, subject: 'تطبيق القرآن الكريم');
        return;
      } catch (_) {
        await Clipboard.setData(ClipboardData(text: message));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم نسخ رابط التطبيق والموقع')),
        );
        return;
      }
    }

    await Share.share(message, subject: 'تطبيق القرآن الكريم');
  }
}
