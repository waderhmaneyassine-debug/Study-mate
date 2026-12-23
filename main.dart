import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // The app still opens with sample content until Firebase is configured.
  }
  runApp(const StudyMateApp());
}

class StudyMateApp extends StatefulWidget {
  const StudyMateApp({super.key});

  @override
  State<StudyMateApp> createState() => _StudyMateAppState();
}

class _StudyMateAppState extends State<StudyMateApp> {
  bool isArabic = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudyMate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2457C5)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F8FC),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: HomePage(
        isArabic: isArabic,
        onLanguageChanged: (value) => setState(() => isArabic = value),
      ),
    );
  }
}

class Resource {
  final String id, type, titleAr, titleFr, descriptionAr, descriptionFr, url;
  final String institution, field, semester, module, language;

  const Resource({
    required this.id,
    required this.type,
    required this.titleAr,
    required this.titleFr,
    required this.descriptionAr,
    required this.descriptionFr,
    required this.url,
    required this.institution,
    required this.field,
    required this.semester,
    required this.module,
    required this.language,
  });

  factory Resource.fromMap(String id, Map<dynamic, dynamic> map) {
    String read(String key) => (map[key] ?? '').toString();
    return Resource(
      id: id,
      type: read('type'),
      titleAr: read('title_ar'),
      titleFr: read('title_fr'),
      descriptionAr: read('description_ar'),
      descriptionFr: read('description_fr'),
      url: read('file_url'),
      institution: read('institution'),
      field: read('field'),
      semester: read('semester'),
      module: read('module'),
      language: read('language'),
    );
  }

  String title(bool ar) => ar && titleAr.isNotEmpty ? titleAr : titleFr;
  String description(bool ar) =>
      ar && descriptionAr.isNotEmpty ? descriptionAr : descriptionFr;
}

const sampleResources = <Resource>[
  Resource(
    id: 'sample1', type: 'PDF',
    titleAr: 'مثال: مدخل إلى منهجية الدراسة',
    titleFr: 'Exemple : Introduction à la méthodologie',
    descriptionAr: 'مورد تجريبي. أضف مواردك من قاعدة البيانات.',
    descriptionFr: 'Ressource de démonstration. Ajoutez vos contenus à la base.',
    url: '', institution: 'Toutes les institutions',
    field: 'Tous les domaines', semester: 'S1',
    module: 'Méthodologie', language: 'fr',
  ),
  Resource(
    id: 'sample2', type: 'GUIDE',
    titleAr: 'دليل الاستعداد للامتحانات',
    titleFr: 'Guide de préparation aux examens',
    descriptionAr: 'نصائح لتنظيم المراجعة والاستعداد.',
    descriptionFr: 'Conseils pour organiser les révisions.',
    url: '', institution: 'Toutes les institutions',
    field: 'Tous les domaines', semester: '',
    module: 'Examens', language: 'ar',
  ),
];

class ResourceRepository {
  Stream<List<Resource>> watchResources() {
    try {
      return FirebaseDatabase.instance.ref('resources').onValue.map((event) {
        final value = event.snapshot.value;
        if (value is Map) {
          final items = <Resource>[];
          value.forEach((key, data) {
            if (data is Map) items.add(Resource.fromMap(key.toString(), data));
          });
          return items;
        }
        return sampleResources;
      }).handleError((_) => sampleResources);
    } catch (_) {
      return Stream.value(sampleResources);
    }
  }
}

class HomePage extends StatefulWidget {
  final bool isArabic;
  final ValueChanged<bool> onLanguageChanged;
  const HomePage({super.key, required this.isArabic, required this.onLanguageChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  String search = '';

  String t(String ar, String fr) => widget.isArabic ? ar : fr;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      ResourceListPage(isArabic: widget.isArabic, section: 'COURSE'),
      ResourceListPage(isArabic: widget.isArabic, section: 'GUIDE'),
      const AboutPage(),
    ];
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('StudyMate', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            TextButton(
              onPressed: () => widget.onLanguageChanged(!widget.isArabic),
              child: Text(widget.isArabic ? 'FR' : 'عربي'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: pages[selectedTab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (i) => setState(() => selectedTab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_outlined), label: t('الرئيسية', 'Accueil')),
            NavigationDestination(icon: const Icon(Icons.menu_book_outlined), label: t('الدروس', 'Cours')),
            NavigationDestination(icon: const Icon(Icons.explore_outlined), label: t('الأدلة', 'Guides')),
            NavigationDestination(icon: const Icon(Icons.info_outline), label: t('حول', 'À propos')),
          ],
        ),
      ),
    );
  }

  Widget _homeContent() {
    return StreamBuilder<List<Resource>>(
      stream: ResourceRepository().watchResources(),
      builder: (context, snapshot) {
        final resources = snapshot.data ?? sampleResources;
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1746A2), Color(0xFF3979E8)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('مرحباً بك في StudyMate', 'Bienvenue sur StudyMate'),
                    style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 9),
                  Text(t('مساحتك للتعلم والنجاح الجامعي', 'Votre espace pour apprendre et réussir'),
                    style: const TextStyle(color: Colors.white70, fontSize: 15)),
                  const SizedBox(height: 20),
                  Text(t('تعلم • نظم • تقدم', 'Apprendre • Organiser • Progresser'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(t('اكتشف الموارد', 'Explorer les ressources'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _sectionCard(Icons.menu_book_rounded, t('فضاء الدروس', 'Espace des cours'),
              t('دروس، ملخصات، عروض وامتحانات سابقة', 'Cours, résumés, présentations et anciens examens'),
              const Color(0xFFEAF1FF), () => setState(() => selectedTab = 1)),
            _sectionCard(Icons.explore_rounded, t('فضاء الأدلة', 'Espace des guides'),
              t('أدلة التدريب والمنهجية والتوجيه', 'Guides de stage, méthodologie et orientation'),
              const Color(0xFFEAF7EF), () => setState(() => selectedTab = 2)),
            const SizedBox(height: 20),
            Text(t('أضيفت مؤخراً', 'Ajoutés récemment'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...resources.take(3).map((r) => ResourceTile(resource: r, isArabic: widget.isArabic)),
            const SizedBox(height: 18),
            Text(t('المحتوى التجريبي سيُستبدل بمواردك عند ربط Firebase.',
                'Le contenu de démonstration sera remplacé par vos ressources après configuration Firebase.'),
              style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        );
      },
    );
  }

  Widget _sectionCard(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Card(
      elevation: 0, color: color, margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Icon(icon, color: const Color(0xFF2457C5), size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class ResourceListPage extends StatefulWidget {
  final bool isArabic;
  final String section;
  const ResourceListPage({super.key, required this.isArabic, required this.section});

  @override
  State<ResourceListPage> createState() => _ResourceListPageState();
}

class _ResourceListPageState extends State<ResourceListPage> {
  String query = '';
  String type = 'ALL';

  String t(String ar, String fr) => widget.isArabic ? ar : fr;

  @override
  Widget build(BuildContext context) {
    final isCourse = widget.section == 'COURSE';
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: StreamBuilder<List<Resource>>(
        stream: ResourceRepository().watchResources(),
        builder: (context, snapshot) {
          final all = snapshot.data ?? sampleResources;
          final filtered = all.where((r) {
            final sectionMatch = isCourse ? r.type != 'GUIDE' : r.type == 'GUIDE';
            final text = '${r.titleAr} ${r.titleFr} ${r.module} ${r.field}'.toLowerCase();
            final queryMatch = text.contains(query.toLowerCase());
            final typeMatch = type == 'ALL' || r.type == type;
            return sectionMatch && queryMatch && typeMatch;
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(isCourse ? t('فضاء الدروس', 'Espace des cours') : t('فضاء الأدلة', 'Espace des guides'),
                style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: t('ابحث عن درس أو وحدة...', 'Rechercher un cours ou module...'),
                  prefixIcon: const Icon(Icons.search),
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, children: (isCourse
                  ? ['ALL', 'PDF', 'RESUME', 'PRESENTATION', 'EXAM']
                  : ['ALL', 'GUIDE']).map((v) => ChoiceChip(
                    label: Text(v == 'ALL' ? t('الكل', 'Tout') : v),
                    selected: type == v, onSelected: (_) => setState(() => type = v),
                  )).toList()),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(t('لا توجد موارد حالياً.', 'Aucune ressource pour le moment.'),
                    textAlign: TextAlign.center),
                ),
              ...filtered.map((r) => ResourceTile(resource: r, isArabic: widget.isArabic)),
            ],
          );
        },
      ),
    );
  }
}

class ResourceTile extends StatelessWidget {
  final Resource resource;
  final bool isArabic;
  const ResourceTile({super.key, required this.resource, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final title = resource.title(isArabic).isEmpty ? 'Untitled' : resource.title(isArabic);
    final subtitle = [
      resource.institution, resource.field, resource.semester, resource.module, resource.type
    ].where((s) => s.isNotEmpty).join(' • ');
    return Card(
      color: Colors.white, elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF1FF),
          child: Icon(resource.type == 'GUIDE' ? Icons.explore : Icons.picture_as_pdf,
            color: const Color(0xFF2457C5)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle.isEmpty ? resource.description(isArabic) : subtitle,
          maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: () async {
          if (resource.url.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(isArabic ? 'هذا مورد تجريبي. أضف رابط الملف في Firebase.' : 'Ressource de démonstration. Ajoutez son lien dans Firebase.')),
            );
            return;
          }
          final uri = Uri.tryParse(resource.url);
          if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isArabic ? 'تعذر فتح الرابط.' : 'Impossible d’ouvrir le lien.')),
              );
            }
          }
        },
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: const [
      Icon(Icons.school_rounded, size: 58, color: Color(0xFF2457C5)),
      SizedBox(height: 12),
      Center(child: Text('StudyMate', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold))),
      SizedBox(height: 12),
      Text('Une plateforme gratuite de ressources et d’accompagnement pour les étudiants des universités et instituts.'),
      SizedBox(height: 8),
      Text('منصة مجانية للموارد والمواكبة التعليمية لطلاب الجامعات والمعاهد.'),
      SizedBox(height: 22),
      Text('Version 1.0 – Prototype', style: TextStyle(color: Colors.black54)),
    ],
  );
}
