import 'package:flutter/material.dart';
import 'package:quran_karim_pro/features/wird/wird_screen.dart';
import 'package:quran_karim_pro/services/wird_screen.dart';


class WirdScreen extends StatelessWidget {
  final void Function(int page) onOpenMushafPage;
  final VoidCallback? onContinueReading;

  const WirdScreen({
    super.key,
    required this.onOpenMushafPage,
    this.onContinueReading,
  });

  @override
  Widget build(BuildContext context) {
    final controller = WirdController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final juzInfo = controller.currentJuzInfo;
        final isCompleted = controller.hasCompletedKhatma;
        final progress = (controller.completedWirdsCount / 30).clamp(0.0, 1.0);

        return Scaffold(
          appBar: AppBar(
            title: const Text('وِرد اليوم'),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // بطاقة ملخص الختمة
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الختمة الحالية',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('عدد الختمات: ${controller.khatmaCount}'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(value: progress, minHeight: 8),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الأوراد المنجزة: ${controller.completedWirdsCount}'),
                          Text('المتبقي: ${controller.remainingWirdsCount}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // البطاقة الرئيسية: إما إتمام الختمة أو تفاصيل الجزء الحالي
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: isCompleted
                      ? _CompletedKhatmaView(
                    khatmaCount: controller.khatmaCount,
                    onRestart: () => controller.restartKhatma(),
                  )
                      : _CurrentJuzView(juzInfo: juzInfo),
                ),
              ),
              const SizedBox(height: 20),

              // أزرار التحكم
              FilledButton.icon(
                onPressed: () {
                  if (onContinueReading != null) {
                    onContinueReading!();
                  } else {
                    onOpenMushafPage(juzInfo.startPage);
                  }
                },
                icon: const Icon(Icons.menu_book),
                label: const Text('تابع قراءة الورد'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: isCompleted
                    ? null
                    : () async {
                  final finishedKhatma =
                  await controller.completeCurrentJuz();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        finishedKhatma
                            ? 'مبارك! أتممت الختمة'
                            : 'تم حفظ إتمام الجزء وتحديث وردك',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  isCompleted ? 'تم إتمام الختمة' : 'أتممت القراءة',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CurrentJuzView extends StatelessWidget {
  final WirdJuzInfo juzInfo;

  const _CurrentJuzView({required this.juzInfo});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          juzInfo.title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          juzInfo.versePreview,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const Divider(height: 28),
        Text('البداية: ${juzInfo.startSurahAndAyah} (ص ${juzInfo.startPage})'),
        const SizedBox(height: 6),
        Text('النهاية: ${juzInfo.endSurahAndAyah} (ص ${juzInfo.endPage})'),
      ],
    );
  }
}

class _CompletedKhatmaView extends StatelessWidget {
  final int khatmaCount;
  final Future<void> Function() onRestart;

  const _CompletedKhatmaView({
    required this.khatmaCount,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.verified, size: 56, color: Colors.green),
        const SizedBox(height: 12),
        Text(
          'أتممت الختمة',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text('إجمالي الختمات المكتملة: $khatmaCount'),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () async => await onRestart(),
          icon: const Icon(Icons.refresh),
          label: const Text('إعادة الختمة'),
        ),
      ],
    );
  }
}