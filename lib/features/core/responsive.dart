import 'package:flutter/material.dart';

class AppResponsive {
  final BuildContext context;
  final MediaQueryData _mq;

  AppResponsive._(this.context, this._mq);

  factory AppResponsive.of(BuildContext context) {
    return AppResponsive._(context, MediaQuery.of(context));
  }

  double get width => _mq.size.width;
  double get height => _mq.size.height;
  double get shortestSide => _mq.size.shortestSide;

  bool get isCompact => width < 600;
  bool get isTablet => shortestSide >= 600;
  bool get isLandscape => width > height;

  /// نسبة تكيّف مضبوطة (بين 0.85 و 1.35) لتجنب التضخم الزائد على التابلت
  double get scaleFactor {
    final baseWidth = isLandscape ? 640.0 : 390.0;
    return (width / baseWidth).clamp(0.85, 1.35);
  }

  /// أبعاد متجاوبة للـ Padding / Margins / Heights
  double dp(double value) => value * scaleFactor;

  /// حجم خط متجاوب مع مراعاة إعدادات تكبير الخط في النظام بحد أقصى آمن
  double sp(double size, {double min = 11, double max = 34}) {
    final scaled = size * scaleFactor;
    return scaled.clamp(min, max);
  }

  /// حشوة أفقية تلقائية للصفحات
  EdgeInsets get pagePadding => EdgeInsets.symmetric(
    horizontal: isTablet ? 28 : dp(12),
    vertical: dp(10),
  );

  /// عدد الأعمدة المناسب للشبكات (مثلاً فهارس أو كروت)
  int gridColumns({int phone = 1, int tablet = 2}) {
    if (isTablet) return isLandscape ? tablet + 1 : tablet;
    return phone;
  }

  /// أقصى عرض للمحتوى في الشاشات الواسعة
  double get maxContentWidth => isTablet ? 820 : double.infinity;
}

extension ResponsiveNum on num {
  double dp(BuildContext context) => AppResponsive.of(context).dp(toDouble());
  double sp(BuildContext context) => AppResponsive.of(context).sp(toDouble());
}
