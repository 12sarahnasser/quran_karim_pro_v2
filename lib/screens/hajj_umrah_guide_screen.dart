import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ritual_guide_model.dart';

class HajjUmrahGuideScreen extends StatefulWidget {
  const HajjUmrahGuideScreen({super.key});

  @override
  State<HajjUmrahGuideScreen> createState() => _HajjUmrahGuideScreenState();
}

class _HajjUmrahGuideScreenState extends State<HajjUmrahGuideScreen>
    with SingleTickerProviderStateMixin {
  static const Color navy = Color(0xFF0A2342);
  static const Color gold = Color(0xFFD4AF37);
  static const String _prefsKey = 'completed_rituals';

  late final TabController _tabController;
  List<RitualStep> _umrahSteps = [];
  List<RitualStep> _hajjSteps = [];
  List<RitualStep> _rulesSteps = [];
  Set<String> _completedIds = {};
  bool _loading = true;
  String? _notice;

  static const List _fallbackUmrahJson = [
  {
  'id': 'umrah_prep_hygiene',
  'title': 'الاستعداد والنظافة (قص الأظافر والشعر والغسل)',
  'summary':
  'تهيئة البدن قبل عقد النية: قص الأظافر وتقليم الشارب وإزالة شعر الإبط والعانة، ثم الغسل والتطيب.',
  'details':
  'يُستحب لمن يريد العمرة أو الحج أن يأخذ من أظفاره وشعره غير الممنوع قبل الإحرام. بعد عقد الإحرام يُمنع قص الأظافر وحلق الشعر حتى التحلل.',
  'tips': [
  'القص والتهذيب يكونان قبل الإحرام وليس بعده',
  'الاغتسال للإحرام مستحب للرجال والنساء',
  'الطيب يوضع في البدن لا في ثوب الإحرام',
  ],
  },
  {
  'id': 'umrah_ihram',
  'title': 'الإحرام والميقات والتلبية',
  'summary':
  'عقد النية لدخول نسك العمرة من الميقات، مع لبس إزار ورداء للرجال، وملابس ساترة مباحة للنساء.',
  'details':
  'ينعقد الإحرام بالنية والتلبية: «لبيك اللهم عمرة»، وتستمر التلبية حتى الشروع في الطواف.',
  'tips': [
  'عدم تجاوز الميقات دون إحرام',
  'التلبية بصوت معتدل للرجال وهادئ للنساء',
  ],
  },
  {
  'id': 'umrah_tawaf',
  'title': 'الطواف بالكعبة (7 أشواط)',
  'summary':
  'الطواف عكس عقارب الساعة مبتدئاً ومنتهياً عند الحجر الأسود، والبيت عن يسارك.',
  'details':
  'يُسن للرجال الاضطباع في طواف القدوم والرمل في الأشواط الثلاثة الأولى، ثم صلاة ركعتين خلف المقام إن تيسر.',
  'tips': [
  'اشتراط الطهارة من الحدث الأصغر والأكبر',
  'عدم مزاحمة الناس عند الحجر الأسود',
  ],
  },
  {
  'id': 'umrah_sai',
  'title': 'السعي بين الصفا والمروة (7 أشواط)',
  'summary':
  'الذهاب من الصفا إلى المروة شوط، والعودة من المروة إلى الصفا شوط ثانٍ، حتى تمام السبعة.',
  'details':
  'يُبدأ عند الصفا بقراءة: «إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ»، ويُهرول الرجال بين العلمين الأخضرين.',
  'tips': [
  'الطهارة مستحبة في السعي',
  'الدعاء في كل شوط بما يفتح الله به',
  ],
  },
  {
  'id': 'umrah_halq_taqsir',
  'title': 'الحلق أو التقصير (التحلل من العمرة)',
  'summary':
  'حلق الرأس بالكامل للرجال (أفضل) أو تقصيره من جميع الجهات، وتقصير قدر أنملة من أطراف الشعر للنساء.',
  'details':
  'بهذا يتم التحلل الكامل من العمرة وتزول جميع محظورات الإحرام. يُمنع على النساء الحلق.',
  'tips': [
  'تعميم التقصير على جميع الرأس',
  'استخدام ماكينة أو شفرة نظيفة ومعقمة',
  ],
  },
  ];

  static const List _fallbackHajjJson = [
  {
  'id': 'hajj_prep_and_types',
  'title': 'الاستعداد وأنساك الحج (تمتع، قران، إفراد)',
  'summary':
  'الاستعداد بالنظافة (قص الأظافر والشعر قبل الإحرام)، واختيار النسك المناسب.',
  'details':
  'التمتع: عمرة ثم تحلل ثم حج يوم 8. القران: حج وعمرة معاً. الإفراد: حج فقط.',
  'tips': [
  'المتمتع عليه هدي، والمُفرد والقارن ليس عليهما هدي واجب',
  ],
  },
  {
  'id': 'hajj_tarwiyah',
  'title': 'يوم التروية (8 ذي الحجة) والمبيت بمنى',
  'summary':
  'الإحرام بالحج (للمتمتع) والتوجه إلى منى، وقصر الصلاة الرباعية دون جمع.',
  'details':
  'تُصلى الصلوات في أوقاتها مع قصر الرباعية (ركعتان للظهر والعصر والعشاء).',
  'tips': [
  'الالتزام بالخيام والتعليمات التنظيمية',
  ],
  },
  {
  'id': 'hajj_arafah',
  'title': 'يوم عرفة (9 ذي الحجة)',
  'summary':
  'الوقوف بعرفة من بعد الزوال حتى غروب الشمس، وهو الركن الأعظم للحج.',
  'details':
  'يُجمع الظهر والعصر جمع تقديم قصراً، ثم يُتفرغ للدعاء والذكر حتى الغروب، ثم النفرة إلى مزدلفة.',
  'tips': [
  'التأكد من وجودك داخل حدود عرفة',
  ],
  },
  {
  'id': 'hajj_muzdalifah',
  'title': 'المبيت بمزدلفة وجمع الحصى',
  'summary':
  'المبيت بمزدلفة وصلاة المغرب والعشاء جمع تأخير، والتقاط حصيات الجمار.',
  'details':
  'يُلتقط ما يكفي لرمي جمرة العقبة وأيام التشريق. يجوز للضعفاء والنساء الانصراف بعد منتصف الليل.',
  'tips': [
  'تجنب الزحام عند الدفع إلى منى',
  ],
  },
  {
  'id': 'hajj_eid_nafr_halq',
  'title': 'يوم النحر (10 ذي الحجة)',
  'summary':
  'رمي جمرة العقبة (7 حصيات)، ثم الهدي، ثم الحلق أو التقصير، ثم طواف الإفاضة والسعي.',
  'details':
  'برمي جمرة العقبة والحلق/التقصير يحصل التحلل الأصغر، وبعد طواف الإفاضة والسعي يحصل التحلل الأكبر.',
  'tips': [
  'قص الأظافر بعد التحلل الأصغر مباح لمن لم يقص قبل الإحرام',
  ],
  },
  {
  'id': 'hajj_tashriq_and_farewell',
  'title': 'أيام التشريق وطواف الوداع',
  'summary':
  'رمي الجمرات الثلاث كل يوم (11، 12، 13 ذي الحجة)، ثم طواف الوداع قبل السفر.',
  'details':
  'من تعجّل في يومين يشترط خروجه من منى قبل غروب الشمس. طواف الوداع واجب على غير الحائض والنفساء.',
  'tips': [
  'الالتزام بمواعيد التفويج',
  ],
  },
  ];

  static const List _fallbackRulesJson = [
  {
  'id': 'rule_nails_hair',
  'title': 'قص الأظافر وحلق الشعر أثناء الإحرام',
  'summary': 'ممنوعان بعد عقد الإحرام وحتى التحلل.',
  'details':
  'في حال مخالفة المحظور عمداً تجب الفدية (إطعام أو صيام أو هدي)، ويُستفتى أهل العلم في الحالات الخاصة.',
  'tips': [
  'إتمام النظافة الشخصية قبل الإحرام يجنبك الحرج',
  ],
  },
  {
  'id': 'rule_clothing_perfume',
  'title': 'المخيط والطيب والصيد',
  'summary':
  'تجنب المفصّل للرجال والطيب في الثياب بعد الإحرام والصيد والمباشرة.',
  'details':
  'المرأة تلبس ما تشاء من الثياب الساترة الشرعية مع مراعاة أحكام النقاب والقفازين.',
  'tips': [
  'الاستعانة بالمظلة أو الحزام الطبي مباحة للرجال',
  ],
  },
  ];

  List<RitualStep> _mapSteps(List source) {
  return source
      .map((e) => RitualStep.fromJson(Map<String, dynamic>.from(e)))
      .toList();
  }

  @override
  void initState() {
  super.initState();
  _tabController = TabController(length: 3, vsync: this);
  _loadGuide();
  }

  Future<void> _loadGuide() async {
  Set<String> savedSet = {};

  try {
  final prefs = await SharedPreferences.getInstance()
      .timeout(const Duration(seconds: 2));
  final saved = prefs.getStringList(_prefsKey) ?? const [];
  savedSet = saved.toSet();
  } catch (_) {
  savedSet = {};
  }

  Map<String, dynamic>? data;
  String? notice;

  try {
  final raw = await rootBundle
      .loadString('assets/data/hajj_umrah_guide.json')
      .timeout(const Duration(seconds: 2));
  final decoded = jsonDecode(raw);
  if (decoded is Map<String, dynamic>) {
  data = decoded;
  }
  } catch (_) {
  data = null;
  notice = 'يتم عرض النسخة المدمجة أوفلاين.';
  }

  List<RitualStep> parseSection(
  String key,
  List fallback,
  ) {
  final rawList = data?[key];
  if (rawList is List && rawList.isNotEmpty) {
  return rawList
      .whereType()
      .map((e) => RitualStep.fromJson(Map<String, dynamic>.from(e)))
      .toList();
  }
  return _mapSteps(fallback);
  }

  if (!mounted) return;
  setState(() {
  _umrahSteps = parseSection('umrah', _fallbackUmrahJson);
  _hajjSteps = parseSection('hajj', _fallbackHajjJson);
  _rulesSteps = parseSection('mahdhurat_and_rules', _fallbackRulesJson);
  _completedIds = savedSet;
  _notice = notice;
  _loading = false;
  });
  }

  Future<void> _toggleCompleted(String id) async {
  setState(() {
  if (_completedIds.contains(id)) {
  _completedIds.remove(id);
  } else {
  _completedIds.add(id);
  }
  });
  try {
  final prefs = await SharedPreferences.getInstance()
      .timeout(const Duration(seconds: 2));
  await prefs.setStringList(_prefsKey, _completedIds.toList());
  } catch (_) {}
  }

  @override
  void dispose() {
  _tabController.dispose();
  super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  return Directionality(
  textDirection: TextDirection.rtl,
  child: Scaffold(
  appBar: AppBar(
  backgroundColor: navy,
  foregroundColor: gold,
  title: const Text('دليل الحج والعمرة'),
  bottom: TabBar(
  controller: _tabController,
  indicatorColor: gold,
  labelColor: gold,
  unselectedLabelColor: Colors.white70,
  tabs: const [
  Tab(text: 'العمرة'),
  Tab(text: 'الحج'),
  Tab(text: 'المحظورات'),
  ],
  ),
  ),
  body: _loading
  ? const Center(child: CircularProgressIndicator(color: navy))
      : Column(
  children: [
  if (_notice != null)
  Container(
  width: double.infinity,
  color: navy.withValues(alpha: 0.08),
  padding: const EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 8,
  ),
  child: Text(
  _notice!,
  style: const TextStyle(fontSize: 12, color: navy),
  ),
  ),
  Expanded(
  child: TabBarView(
  controller: _tabController,
  children: [
  _buildStepsList(_umrahSteps),
  _buildStepsList(_hajjSteps),
  _buildStepsList(_rulesSteps),
  ],
  ),
  ),
  ],
  ),
  ),
  );
  }

  Widget _buildStepsList(List<RitualStep> steps) {
  return ListView.builder(
  padding: const EdgeInsets.all(12),
  itemCount: steps.length,
  itemBuilder: (context, index) {
  final step = steps[index];
  final done = _completedIds.contains(step.id);

  return Card(
  margin: const EdgeInsets.only(bottom: 10),
  shape: RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(12),
  side: BorderSide(color: done ? gold : Colors.black12),
  ),
  child: ExpansionTile(
  leading: Checkbox(
  activeColor: navy,
  value: done,
  onChanged: (_) => _toggleCompleted(step.id),
  ),
  title: Text(
  '${index + 1}. ${step.title}',
  style: const TextStyle(fontWeight: FontWeight.bold, color: navy),
  ),
  subtitle: Text(step.summary),
  children: [
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
  child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
  if (step.details.isNotEmpty) ...[
  Text(
  step.details,
  style: const TextStyle(height: 1.5),
  ),
  const SizedBox(height: 8),
  ],
  ...step.tips.map(
  (tip) => Padding(
  padding: const EdgeInsets.only(top: 6),
  child: Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
  const Icon(Icons.star, size: 16, color: gold),
  const SizedBox(width: 8),
  Expanded(child: Text(tip)),
  ],
  ),
  ),
  ),
  ],
  ),
  ),
  ],
  ),
  );
  },
  );
  }
}