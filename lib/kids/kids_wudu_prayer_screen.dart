import 'package:flutter/material.dart';

class KidsWuduPrayerScreen extends StatelessWidget {
  const KidsWuduPrayerScreen({super.key});

  static const _navy = Color(0xFF0B1F3A);
  static const _navyStrip = Color(0xFF132E52);
  static const _gold = Color(0xFFE7C778);
  static const _water = Color(0xFF2EA8E5);
  static const _softBg = Color(0xFFF4F6FA);

  static const List<_GuideStep> _wuduSteps = [
    _GuideStep(
      number: 1,
      title: 'النية والتسمية',
      subtitle: 'أقول بسم الله وأنوي بقلبي إني أتوضأ للصلاة.',
      tip: 'في المذهب الشافعي النية ركن، وتكون مع أول غسل الوجه.',
      visualType: _VisualType.wuduIntention,
    ),
    _GuideStep(
      number: 2,
      title: 'غسل الكفين',
      subtitle: 'أغسل كفيّ ثلاث مرات مع تخليل الأصابع.',
      tip: 'سنّة مؤكدة قبل البدء.',
      visualType: _VisualType.wuduHands,
    ),
    _GuideStep(
      number: 3,
      title: 'المضمضة والاستنشاق',
      subtitle: 'أدير الماء في فمي ثم أستنشق وأستنثر ثلاث مرات.',
      tip: 'بلطف ومن غير إسراف في الماء.',
      visualType: _VisualType.wuduRinse,
    ),
    _GuideStep(
      number: 4,
      title: 'غسل الوجه (ركن)',
      subtitle:
      'أغسل وجهي كاملاً من منابت الشعر إلى أسفل الذقن، ومن الأذن للأذن.',
      tip: 'أستحضر النية هنا.',
      visualType: _VisualType.wuduFace,
    ),
    _GuideStep(
      number: 5,
      title: 'غسل اليدين إلى المرفقين (ركن)',
      subtitle: 'أغسل يدي اليمنى مع المرفق 3 مرات، ثم اليسرى مثلها.',
      tip: 'أبدأ باليمين.',
      visualType: _VisualType.wuduArms,
    ),
    _GuideStep(
      number: 6,
      title: 'مسح الرأس (ركن)',
      subtitle: 'أمرّر يدي المبللتين على جزء من رأسي أو كله.',
      tip: 'في الشافعية يجزئ مسح بعض الرأس، ومسح الكامل أفضل.',
      visualType: _VisualType.wuduHead,
    ),
    _GuideStep(
      number: 7,
      title: 'غسل الرجلين إلى الكعبين (ركن)',
      subtitle: 'أغسل رجلي اليمنى مع الكعبين 3 مرات، ثم اليسرى مثلها.',
      tip: 'أتأكد من وصول الماء للكعبين وبين الأصابع.',
      visualType: _VisualType.wuduFeet,
    ),
    _GuideStep(
      number: 8,
      title: 'الترتيب والدعاء',
      subtitle:
      'أحافظ على الترتيب، وأقول: أشهد أن لا إله إلا الله وأشهد أن محمداً رسول الله.',
      tip: 'الترتيب ركن في المذهب الشافعي.',
      visualType: _VisualType.wuduDone,
    ),
  ];

  static const List<_GuideStep> _prayerSteps = [
    _GuideStep(
      number: 1,
      title: 'استقبال القبلة والنية',
      subtitle: 'أقف متجهاً للقبلة وأنوي الصلاة التي سأصليها.',
      tip: 'الهدوء والخشوع قبل التكبير.',
      visualType: _VisualType.prayerStand,
    ),
    _GuideStep(
      number: 2,
      title: 'تكبيرة الإحرام',
      subtitle: 'أرفع يدي حذو منكبي وأقول: الله أكبر.',
      tip: 'بها تبدأ الصلاة.',
      visualType: _VisualType.prayerTakbir,
    ),
    _GuideStep(
      number: 3,
      title: 'القيام وقراءة الفاتحة',
      subtitle:
      'أضع يدي اليمنى على اليسرى أسفل صدري، وأقرأ سورة الفاتحة ثم سورة قصيرة.',
      tip: 'قراءة الفاتحة ركن في كل ركعة عند الشافعية.',
      visualType: _VisualType.prayerQiyam,
    ),
    _GuideStep(
      number: 4,
      title: 'الركوع',
      subtitle:
      'أنحني وأضع يدي على ركبتي، وأقول: سبحان ربي العظيم (3 مرات).',
      tip: 'أطمئن في الركوع ولا أستعجل.',
      visualType: _VisualType.prayerRuku,
    ),
    _GuideStep(
      number: 5,
      title: 'الرفع والاعتدال',
      subtitle: 'أقف معتدلاً وأقول: سمع الله لمن حمده، ربنا ولك الحمد.',
      tip: 'الاعتدال ركن مع الطمأنينة.',
      visualType: _VisualType.prayerStand,
    ),
    _GuideStep(
      number: 6,
      title: 'السجود',
      subtitle:
      'أسجد على الجبهة والأنف والكفين والركبتين وأطراف القدمين، وأقول: سبحان ربي الأعلى (3 مرات).',
      tip: 'أدعو في السجود بما أحب من الخير.',
      visualType: _VisualType.prayerSujud,
    ),
    _GuideStep(
      number: 7,
      title: 'الجلوس بين السجدتين والتشهد',
      subtitle:
      'أجلس بين السجدتين وأقول: رب اغفر لي، وفي النهاية أقرأ التشهد والصلاة الإبراهيمية.',
      tip: 'الجلوس للتشهد الأخير والافتراش من هدي الشافعية.',
      visualType: _VisualType.prayerSit,
    ),
    _GuideStep(
      number: 8,
      title: 'التسليم',
      subtitle:
      'ألتفت يميناً وأقول: السلام عليكم ورحمة الله، ثم يساراً مثلها.',
      tip: 'به أخرج من الصلاة.',
      visualType: _VisualType.prayerSalam,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _softBg,
        appBar: AppBar(
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تعليم الوضوء والصلاة للأطفال',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              Text(
                'أيقونات محسّنة على المذهب الشافعي',
                style: TextStyle(fontSize: 12, color: _gold),
              ),
            ],
          ),
          bottom: const TabBar(
            indicatorColor: _gold,
            indicatorWeight: 3,
            labelColor: _gold,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.water_drop_outlined), text: 'الوضوء'),
              Tab(icon: Icon(Icons.mosque_outlined), text: 'الصلاة'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _StepsTab(
              bannerTitle: 'خطوات الوضوء بالأيقونات',
              bannerSubtitle: 'اضغط على الرسم لتكبيره أو على الدائرة لإتمامه',
              steps: _wuduSteps,
            ),
            _StepsTab(
              bannerTitle: 'أوضاع الصلاة خطوة بخطوة',
              bannerSubtitle: 'تكبيرة الإحرام، الركوع، السجود، والتشهد',
              steps: _prayerSteps,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepsTab extends StatefulWidget {
  final String bannerTitle;
  final String bannerSubtitle;
  final List<_GuideStep> steps;

  const _StepsTab({
    required this.bannerTitle,
    required this.bannerSubtitle,
    required this.steps,
  });

  @override
  State<_StepsTab> createState() => _StepsTabState();
}

class _StepsTabState extends State<_StepsTab> {
  final Set<int> _completed = <int>{};

  void _openFocusViewer(int startIndex) {
    var currentIndex = startIndex;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) {
          final step = widget.steps[currentIndex];
          final isDone = _completed.contains(step.number);

          return Container(
            margin: const EdgeInsets.only(top: 70),
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'خطوة ${step.number} من ${widget.steps.length}',
                      style: const TextStyle(
                        color: KidsWuduPrayerScreen._navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    color: KidsWuduPrayerScreen._softBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: KidsWuduPrayerScreen._gold,
                      width: 1.5,
                    ),
                  ),
                  child: CustomPaint(painter: _PoseIconPainter(step.visualType)),
                ),
                const SizedBox(height: 14),
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: KidsWuduPrayerScreen._navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: KidsWuduPrayerScreen._softBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '💡 ${step.tip}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: KidsWuduPrayerScreen._navyStrip,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: currentIndex > 0
                          ? () => setSheetState(() => currentIndex--)
                          : null,
                      icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                      label: const Text('السابق'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: isDone
                            ? KidsWuduPrayerScreen._gold
                            : KidsWuduPrayerScreen._navy,
                        foregroundColor: isDone
                            ? KidsWuduPrayerScreen._navy
                            : Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          if (isDone) {
                            _completed.remove(step.number);
                          } else {
                            _completed.add(step.number);
                          }
                        });
                        setSheetState(() {});
                      },
                      icon: Icon(
                        isDone ? Icons.check_circle : Icons.check,
                        size: 18,
                      ),
                      label: Text(isDone ? 'مكتملة' : 'إتمام'),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: currentIndex < widget.steps.length - 1
                          ? () => setSheetState(() => currentIndex++)
                          : null,
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      label: const Text('التالي'),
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
    final progress = _completed.length / widget.steps.length;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: KidsWuduPrayerScreen._navyStrip,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: KidsWuduPrayerScreen._gold.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.bannerTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.bannerSubtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          KidsWuduPrayerScreen._gold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_completed.length}/${widget.steps.length}',
                    style: const TextStyle(
                      color: KidsWuduPrayerScreen._gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...widget.steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isDone = _completed.contains(step.number);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDone ? KidsWuduPrayerScreen._navy : Colors.black12,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => _openFocusViewer(index),
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: KidsWuduPrayerScreen._softBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: KidsWuduPrayerScreen._gold.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                          child: CustomPaint(
                            painter: _PoseIconPainter(step.visualType),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: isDone
                                      ? KidsWuduPrayerScreen._gold
                                      : KidsWuduPrayerScreen._navy,
                                  child: Text(
                                    '${step.number}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDone
                                          ? KidsWuduPrayerScreen._navy
                                          : Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    step.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: KidsWuduPrayerScreen._navy,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      if (isDone) {
                                        _completed.remove(step.number);
                                      } else {
                                        _completed.add(step.number);
                                      }
                                    });
                                  },
                                  icon: Icon(
                                    isDone
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: isDone
                                        ? KidsWuduPrayerScreen._navy
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              step.subtitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: KidsWuduPrayerScreen._softBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '💡 ${step.tip}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: KidsWuduPrayerScreen._navyStrip,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

enum _VisualType {
  wuduIntention,
  wuduHands,
  wuduRinse,
  wuduFace,
  wuduArms,
  wuduHead,
  wuduFeet,
  wuduDone,
  prayerStand,
  prayerTakbir,
  prayerQiyam,
  prayerRuku,
  prayerSujud,
  prayerSit,
  prayerSalam,
}

class _GuideStep {
  final int number;
  final String title;
  final String subtitle;
  final String tip;
  final _VisualType visualType;

  const _GuideStep({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.tip,
    required this.visualType,
  });
}

class _PoseIconPainter extends CustomPainter {
  final _VisualType type;

  const _PoseIconPainter(this.type);

  void _drawMat(Canvas canvas, Size size) {
    final matPaint = Paint()
      ..color = KidsWuduPrayerScreen._gold.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.84, size.width * 0.76, 6),
        const Radius.circular(3),
      ),
      matPaint,
    );
  }

  void _drawDrop(Canvas canvas, Offset center, double r) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r * 1.4)
      ..quadraticBezierTo(center.dx + r * 1.2, center.dy + r * 0.2, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx - r * 1.2, center.dy + r * 0.2, center.dx, center.dy - r * 1.4)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = KidsWuduPrayerScreen._water,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyStroke = Paint()
      ..color = KidsWuduPrayerScreen._navy
      ..strokeWidth = w * 0.052
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentStroke = Paint()
      ..color = KidsWuduPrayerScreen._gold
      ..strokeWidth = w * 0.045
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final headFill = Paint()
      ..color = KidsWuduPrayerScreen._navy
      ..style = PaintingStyle.fill;

    switch (type) {
      case _VisualType.prayerTakbir:
        _drawMat(canvas, size);
        canvas.drawCircle(Offset(w * 0.5, h * 0.24), w * 0.085, headFill);
        canvas.drawLine(Offset(w * 0.5, h * 0.34), Offset(w * 0.5, h * 0.64), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.36, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.64, h * 0.84), bodyStroke);
        // ذراعان مرفوعتان للتكبير
        canvas.drawLine(Offset(w * 0.5, h * 0.45), Offset(w * 0.25, h * 0.22), accentStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.45), Offset(w * 0.75, h * 0.22), accentStroke);
        canvas.drawCircle(Offset(w * 0.25, h * 0.21), w * 0.032, headFill);
        canvas.drawCircle(Offset(w * 0.75, h * 0.21), w * 0.032, headFill);
        break;

      case _VisualType.prayerQiyam:
        _drawMat(canvas, size);
        canvas.drawCircle(Offset(w * 0.5, h * 0.23), w * 0.085, headFill);
        canvas.drawLine(Offset(w * 0.5, h * 0.33), Offset(w * 0.5, h * 0.64), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.37, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.63, h * 0.84), bodyStroke);
        // اليدان على الصدر
        canvas.drawLine(Offset(w * 0.5, h * 0.44), Offset(w * 0.36, h * 0.53), bodyStroke);
        canvas.drawLine(Offset(w * 0.36, h * 0.53), Offset(w * 0.56, h * 0.51), accentStroke);
        break;

      case _VisualType.prayerRuku:
        _drawMat(canvas, size);
        // ظهر مستقيم + رأس منحني + يد على الركبة
        canvas.drawLine(Offset(w * 0.64, h * 0.46), Offset(w * 0.32, h * 0.46), bodyStroke);
        canvas.drawCircle(Offset(w * 0.23, h * 0.52), w * 0.08, headFill);
        canvas.drawLine(Offset(w * 0.64, h * 0.46), Offset(w * 0.64, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.52, h * 0.46), Offset(w * 0.58, h * 0.70), accentStroke);
        canvas.drawLine(Offset(w * 0.58, h * 0.70), Offset(w * 0.64, h * 0.70), accentStroke);
        break;

      case _VisualType.prayerSujud:
        _drawMat(canvas, size);
        canvas.drawCircle(Offset(w * 0.23, h * 0.74), w * 0.075, headFill);
        canvas.drawLine(Offset(w * 0.29, h * 0.72), Offset(w * 0.62, h * 0.52), bodyStroke);
        canvas.drawLine(Offset(w * 0.62, h * 0.52), Offset(w * 0.72, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.36, h * 0.68), Offset(w * 0.23, h * 0.83), accentStroke);
        break;

      case _VisualType.prayerSit:
        _drawMat(canvas, size);
        canvas.drawCircle(Offset(w * 0.54, h * 0.26), w * 0.08, headFill);
        canvas.drawLine(Offset(w * 0.54, h * 0.35), Offset(w * 0.52, h * 0.64), bodyStroke);
        canvas.drawLine(Offset(w * 0.52, h * 0.64), Offset(w * 0.33, h * 0.67), bodyStroke);
        canvas.drawLine(Offset(w * 0.33, h * 0.67), Offset(w * 0.33, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.52, h * 0.48), Offset(w * 0.38, h * 0.58), accentStroke);
        break;

      case _VisualType.prayerSalam:
        _drawMat(canvas, size);
        canvas.drawCircle(Offset(w * 0.5, h * 0.30), w * 0.085, headFill);
        canvas.drawLine(Offset(w * 0.5, h * 0.40), Offset(w * 0.5, h * 0.84), bodyStroke);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.30), width: w * 0.54, height: h * 0.34),
          -0.35,
          1.2,
          false,
          accentStroke,
        );
        break;

      case _VisualType.prayerStand:
        _drawMat(canvas, size);
        canvas.drawCircle(Offset(w * 0.5, h * 0.24), w * 0.085, headFill);
        canvas.drawLine(Offset(w * 0.5, h * 0.34), Offset(w * 0.5, h * 0.64), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.37, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.63, h * 0.84), bodyStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.43), Offset(w * 0.35, h * 0.63), accentStroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.43), Offset(w * 0.65, h * 0.63), accentStroke);
        break;

      case _VisualType.wuduIntention:
        canvas.drawCircle(Offset(w * 0.47, h * 0.53), w * 0.20, bodyStroke);
        _drawDrop(canvas, Offset(w * 0.72, h * 0.28), w * 0.07);
        break;

      case _VisualType.wuduHands:
      case _VisualType.wuduArms:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(w * 0.34, h * 0.56), width: w * 0.19, height: h * 0.33),
            Radius.circular(w * 0.09),
          ),
          bodyStroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(w * 0.66, h * 0.56), width: w * 0.19, height: h * 0.33),
            Radius.circular(w * 0.09),
          ),
          bodyStroke,
        );
        _drawDrop(canvas, Offset(w * 0.34, h * 0.25), w * 0.055);
        _drawDrop(canvas, Offset(w * 0.66, h * 0.25), w * 0.055);
        break;

      case _VisualType.wuduFace:
      case _VisualType.wuduRinse:
        canvas.drawCircle(Offset(w * 0.5, h * 0.54), w * 0.21, bodyStroke);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.54), width: w * 0.60, height: h * 0.60),
          3.4,
          2.6,
          false,
          Paint()
            ..color = KidsWuduPrayerScreen._water
            ..strokeWidth = w * 0.045
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round,
        );
        _drawDrop(canvas, Offset(w * 0.5, h * 0.19), w * 0.055);
        break;

      case _VisualType.wuduHead:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.58), width: w * 0.54, height: h * 0.48),
          3.14,
          3.14,
          false,
          bodyStroke,
        );
        canvas.drawLine(Offset(w * 0.22, h * 0.39), Offset(w * 0.78, h * 0.39), accentStroke);
        _drawDrop(canvas, Offset(w * 0.5, h * 0.21), w * 0.055);
        break;

      case _VisualType.wuduFeet:
        _drawMat(canvas, size);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.20, h * 0.55, w * 0.25, h * 0.22),
            Radius.circular(w * 0.07),
          ),
          bodyStroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.55, h * 0.55, w * 0.25, h * 0.22),
            Radius.circular(w * 0.07),
          ),
          accentStroke,
        );
        _drawDrop(canvas, Offset(w * 0.5, h * 0.30), w * 0.06);
        break;

      case _VisualType.wuduDone:
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.25, bodyStroke);
        canvas.drawLine(Offset(w * 0.37, h * 0.51), Offset(w * 0.48, h * 0.62), accentStroke);
        canvas.drawLine(Offset(w * 0.48, h * 0.62), Offset(w * 0.66, h * 0.40), accentStroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PoseIconPainter oldDelegate) =>
      oldDelegate.type != type;
}