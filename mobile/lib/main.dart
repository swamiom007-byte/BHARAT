import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF17233E);
const saffron = Color(0xFFEE8737);
const mediaChannel = MethodChannel('in.bharat.ai/offline_media');

void main() {
  runApp(const BharatAiApp());
}

class BharatAiApp extends StatelessWidget {
  const BharatAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BHARAT AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: saffron,
          primary: saffron,
          secondary: const Color(0xFF2F9B70),
          surface: const Color(0xFFF7F8FB),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
          surfaceTintColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFEDF0F4)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE6EAF0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE6EAF0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: saffron, width: 1.5),
          ),
        ),
      ),
      home: const StudioPage(),
    );
  }
}

class ProjectDraft {
  const ProjectDraft({
    required this.id,
    required this.title,
    required this.type,
    required this.prompt,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String type;
  final String prompt;
  final DateTime createdAt;

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'prompt': prompt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ProjectDraft.fromJson(Map<String, dynamic> json) => ProjectDraft(
        id: json['id'] as String,
        title: json['title'] as String,
        type: json['type'] as String,
        prompt: json['prompt'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  int _selectedTab = 0;
  bool _isHindi = false;
  bool _isLoading = true;
  List<ProjectDraft> _projects = [];

  String text(String english, String hindi) => _isHindi ? hindi : english;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getStringList('bharat-ai-projects') ?? [];
      final loaded = <ProjectDraft>[];
      for (final item in saved) {
        try {
          loaded.add(ProjectDraft.fromJson(
            jsonDecode(item) as Map<String, dynamic>,
          ));
        } on FormatException {
          // Ignore an invalid saved row while preserving other local drafts.
        } on TypeError {
          // Ignore an invalid saved row while preserving other local drafts.
        }
      }
      if (!mounted) return;
      setState(() {
        _projects = loaded;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage(
        text('Could not load saved drafts.', '无法载入已保存的草稿。'),
      );
    }
  }

  Future<void> _saveProject(ProjectDraft project) async {
    final nextProjects = [project, ..._projects];
    final preferences = await SharedPreferences.getInstance();
    final saved = nextProjects.map((item) => jsonEncode(item.toJson())).toList();
    final didSave = await preferences.setStringList('bharat-ai-projects', saved);
    if (!didSave) {
      throw StateError('The draft could not be saved on this device.');
    }
    if (!mounted) return;
    setState(() => _projects = nextProjects);
    _showMessage(text('Draft saved on this device.', 'ड्राफ्ट इस डिवाइस पर सेव हुआ।'));
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openNewProject({String initialType = 'Video'}) async {
    final project = await showModalBottomSheet<ProjectDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectForm(
        isHindi: _isHindi,
        initialType: initialType,
      ),
    );
    if (project == null) return;
    try {
      await _saveProject(project);
    } catch (error) {
      _showMessage(text(
        'Could not save this draft. Please try again.',
        'ड्राफ्ट सेव नहीं हुआ। कृपया फिर कोशिश करें।',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF28A36), Colors.white, Color(0xFF2F9B70)],
                  stops: [0, .5, .5],
                ),
              ),
              child: const Icon(Icons.auto_awesome, color: navy, size: 17),
            ),
            const SizedBox(width: 10),
            const Text(
              'BHARAT AI',
              style: TextStyle(
                color: navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<bool>(
            tooltip: text('Choose language', 'भाषा चुनें'),
            initialValue: _isHindi,
            onSelected: (value) => setState(() => _isHindi = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: false, child: Text('English')),
              PopupMenuItem(value: true, child: Text('हिन्दी')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text(
                  _isHindi ? 'हि' : 'EN',
                  style: const TextStyle(
                    color: navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 4, right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFFFF3E7),
              child: Text(
                'G',
                style: TextStyle(color: Color(0xFFD67931), fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(
                index: _selectedTab,
                children: [
                  _homePage(),
                  _projectsPage(),
                  _infoPage(
                    title: text('Downloads', 'डाउनलोड'),
                    icon: Icons.download_outlined,
                    message: text(
                      'Offline creations are saved to Downloads/BharatAI on recent Android devices. Check that folder with the Files app.',
                      'नई Android डिवाइस पर ऑफ़लाइन फ़ाइलें Downloads/BharatAI में सेव होती हैं। Files app में यह folder देखें।',
                    ),
                  ),
                  _settingsPage(),
                ],
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: text('Home', 'होम'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.folder_outlined),
            selectedIcon: const Icon(Icons.folder_rounded),
            label: text('Projects', 'प्रोजेक्ट'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.download_outlined),
            selectedIcon: const Icon(Icons.download_rounded),
            label: text('Downloads', 'डाउनलोड'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: text('Settings', 'सेटिंग्स'),
          ),
        ],
      ),
    );
  }

  Widget _homePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        _heroCard(),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OfflineCreatePage(isHindi: _isHindi),
              ),
            ),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8F7F1),
              child: Icon(Icons.offline_bolt_rounded, color: Color(0xFF379D76)),
            ),
            title: Text(text('Offline creative tools', 'ऑफ़लाइन क्रिएटिव टूल')),
            subtitle: Text(
              text(
                'Create an image, silent video, music loop, or record your own voice.',
                'इमेज, बिना आवाज़ वाला वीडियो, संगीत बनाएं या अपनी आवाज़ रिकॉर्ड करें।',
              ),
              style: const TextStyle(fontSize: 10),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
          ),
        ),
        const SizedBox(height: 27),
        _sectionTitle(
          text('Create something', 'कुछ नया बनाएं'),
          text('Start with an idea and save a project draft.', 'आइडिया से शुरुआत करें और प्रोजेक्ट ड्राफ्ट सेव करें।'),
        ),
        const SizedBox(height: 12),
        _creationCard(
          title: text('Video project', 'वीडियो प्रोजेक्ट'),
          subtitle: text('Bring your scenes to life', 'अपने दृश्य को कहानी बनाएं'),
          icon: Icons.play_circle_outline_rounded,
          tone: const Color(0xFFFFF0E4),
          iconColor: saffron,
          type: 'Video',
        ),
        const SizedBox(height: 9),
        _creationCard(
          title: text('Music project', 'संगीत प्रोजेक्ट'),
          subtitle: text('Find a sound for your story', 'अपने विचारों के लिए धुन बनाएं'),
          icon: Icons.music_note_rounded,
          tone: const Color(0xFFF0EDFF),
          iconColor: const Color(0xFF7866CD),
          type: 'Music',
        ),
        const SizedBox(height: 9),
        _creationCard(
          title: text('Voiceover', 'वॉइसओवर'),
          subtitle: text('Give your story a voice', 'अपनी कहानी को आवाज़ दें'),
          icon: Icons.graphic_eq_rounded,
          tone: const Color(0xFFE8F7F1),
          iconColor: const Color(0xFF379D76),
          type: 'Voice',
        ),
        const SizedBox(height: 27),
        Row(
          children: [
            Expanded(child: _sectionTitle(text('Recent projects', 'हाल के प्रोजेक्ट'), null)),
            TextButton(
              onPressed: () => setState(() => _selectedTab = 1),
              child: Text(text('View all', 'सभी देखें')),
            ),
          ],
        ),
        const SizedBox(height: 5),
        _projectList(compact: true),
        const SizedBox(height: 20),
        _localNote(),
      ],
    );
  }

  Widget _heroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [navy, Color(0xFF293C5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -34,
            child: Icon(
              Icons.auto_awesome,
              size: 132,
              color: Colors.white.withValues(alpha: .07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '✦  CREATE WITHOUT LIMITS',
                style: TextStyle(
                  color: const Color(0xFFF7B478),
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                text('Your next big idea starts here.', 'आपका अगला बड़ा आइडिया यहाँ से शुरू होता है।'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  height: 1.18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                text(
                  'Turn a simple thought into a story worth sharing.',
                  'एक छोटे से विचार को साझा करने लायक कहानी बनाएं।',
                ),
                style: const TextStyle(
                  color: Color(0xFFC0C8D6),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _openNewProject,
                style: FilledButton.styleFrom(
                  backgroundColor: saffron,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: Text(text('Create new', 'नया बनाएं')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String? subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF8B97A8), fontSize: 11)),
        ],
      ],
    );
  }

  Widget _creationCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color tone,
    required Color iconColor,
    required String type,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openNewProject(initialType: type),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(11)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Color(0xFF39465F), fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: Color(0xFF98A2B1), fontSize: 10)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFADB7C4), size: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _projectsPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
      children: [
        _sectionTitle(text('My projects', 'मेरे प्रोजेक्ट'), text('Drafts saved on this device', 'इस डिवाइस पर सेव किए गए ड्राफ्ट')),
        const SizedBox(height: 15),
        _projectList(compact: false),
        if (_projects.isNotEmpty) ...[
          const SizedBox(height: 16),
          _localNote(),
        ],
      ],
    );
  }

  Widget _projectList({required bool compact}) {
    if (_projects.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 25),
          child: Column(
            children: [
              const Icon(Icons.lightbulb_outline_rounded, size: 30, color: saffron),
              const SizedBox(height: 9),
              Text(
                text('Your creative journey starts here.', 'आपकी रचनात्मक यात्रा यहीं से शुरू होती है।'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: navy, fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 5),
              Text(
                text('Create a project draft to keep your ideas in one place.', 'अपने विचारों को एक जगह रखने के लिए प्रोजेक्ट ड्राफ्ट बनाएं।'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF929EAE), fontSize: 11),
              ),
              const SizedBox(height: 9),
              TextButton.icon(
                onPressed: _openNewProject,
                icon: const Icon(Icons.add, size: 17),
                label: Text(text('Create your first project', 'पहला प्रोजेक्ट बनाएं')),
              ),
            ],
          ),
        ),
      );
    }
    final rows = compact ? _projects.take(3) : _projects;
    return Column(
      children: rows.map((project) {
        final icon = switch (project.type) {
          'Music' => Icons.music_note_rounded,
          'Voice' => Icons.graphic_eq_rounded,
          _ => Icons.play_circle_outline_rounded,
        };
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFFFF0E4),
              child: Icon(icon, color: saffron, size: 19),
            ),
            title: Text(project.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            subtitle: Text(project.prompt, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
            trailing: Text(
              text('Draft', 'ड्राफ्ट'),
              style: const TextStyle(color: Color(0xFFC87936), fontSize: 10),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _localNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5EA),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: saffron, size: 17),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text(
                  'Drafts stay on this device. AI generation and account sign-in are not connected yet.',
                  'ड्राफ्ट इसी डिवाइस पर रहते हैं। AI जनरेशन और अकाउंट लॉगिन अभी कनेक्ट नहीं हैं।',
              ),
              style: const TextStyle(color: Color(0xFF8A6A4D), fontSize: 10, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoPage({required String title, required IconData icon, required String message}) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
      children: [
        _sectionTitle(title, null),
        const SizedBox(height: 15),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFFFF0E4),
                  child: Icon(icon, color: saffron),
                ),
                const SizedBox(height: 14),
                Text(message, style: const TextStyle(color: Color(0xFF778499), fontSize: 12, height: 1.6)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _settingsPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
      children: [
        _sectionTitle(text('Settings', 'सेटिंग्स'), null),
        const SizedBox(height: 15),
        Card(
          child: ListTile(
            leading: const Icon(Icons.language_rounded, color: saffron),
            title: Text(text('Language', 'भाषा')),
            subtitle: Text(_isHindi ? 'हिन्दी' : 'English'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => setState(() => _isHindi = !_isHindi),
          ),
        ),
        const SizedBox(height: 12),
        _localNote(),
      ],
    );
  }
}

class ProjectForm extends StatefulWidget {
  const ProjectForm({
    required this.isHindi,
    required this.initialType,
    super.key,
  });

  final bool isHindi;
  final String initialType;

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _promptController = TextEditingController();
  late String _type = widget.initialType;

  String text(String english, String hindi) => widget.isHindi ? hindi : english;

  @override
  void dispose() {
    _titleController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    Navigator.of(context).pop(
      ProjectDraft(
        id: now.microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        type: _type,
        prompt: _promptController.text.trim(),
        createdAt: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF7F8FB),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(color: const Color(0xFFD8DDE5), borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  text('Start a creative project', 'नया क्रिएटिव प्रोजेक्ट शुरू करें'),
                  style: const TextStyle(color: navy, fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  text('This saves a draft only; AI generation is not connected yet.', 'यह केवल ड्राफ्ट सेव करता है; AI जनरेशन अभी कनेक्ट नहीं है।'),
                  style: const TextStyle(color: Color(0xFF8793A3), fontSize: 11),
                ),
                const SizedBox(height: 18),
                Text(text('What are you creating?', 'आप क्या बना रहे हैं?'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  children: [
                    _typeButton('Video', text('Video', 'वीडियो'), Icons.play_arrow_rounded),
                    _typeButton('Music', text('Music', 'संगीत'), Icons.music_note_rounded),
                    _typeButton('Voice', text('Voice', 'आवाज़'), Icons.graphic_eq_rounded),
                  ],
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _titleController,
                  maxLength: 70,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: text('Project name', 'प्रोजेक्ट का नाम'),
                    hintText: text('e.g. Monsoon in Mumbai', 'जैसे: मुंबई की मानसूनी शाम'),
                    counterText: '',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? text('Enter a project name.', 'प्रोजेक्ट का नाम लिखें।')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _promptController,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    alignLabelWithHint: true,
                    labelText: text('Describe your idea', 'अपना आइडिया बताएं'),
                    hintText: text(
                      'A cinematic scene of rain over a lively Mumbai street…',
                      'मुंबई की रौनक भरी सड़क पर बारिश का सिनेमाई दृश्य…',
                    ),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? text('Add a short idea to continue.', 'जारी रखने के लिए छोटा-सा आइडिया लिखें।')
                      : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(text('Cancel', 'रद्द करें')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: saffron,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.save_outlined, size: 17),
                        label: Text(text('Save draft', 'ड्राफ्ट सेव करें')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String value, String label, IconData icon) {
    final isSelected = _type == value;
    return ChoiceChip(
      avatar: Icon(icon, size: 15, color: isSelected ? saffron : const Color(0xFF7C8798)),
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _type = value),
      selectedColor: const Color(0xFFFFF0E4),
      side: BorderSide(color: isSelected ? const Color(0xFFF1B47F) : const Color(0xFFE6EAF0)),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFFCF702C) : const Color(0xFF7C8798),
        fontSize: 11,
      ),
      showCheckmark: false,
    );
  }
}

class OfflineCreatePage extends StatefulWidget {
  const OfflineCreatePage({required this.isHindi, super.key});

  final bool isHindi;

  @override
  State<OfflineCreatePage> createState() => _OfflineCreatePageState();
}

class _OfflineCreatePageState extends State<OfflineCreatePage> {
  final _titleController = TextEditingController();
  final _promptController = TextEditingController();
  bool _busy = false;
  bool _recording = false;
  String? _voicePath;
  Uint8List? _imagePreview;
  String? _lastOutput;

  String text(String english, String hindi) => widget.isHindi ? hindi : english;

  @override
  void dispose() {
    _titleController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  String get _title {
    final value = _titleController.text.trim();
    return value.isEmpty ? 'Bharat AI creation' : value;
  }

  String get _prompt {
    final value = _promptController.text.trim();
    return value.isEmpty ? 'An Indian sunset over a peaceful landscape' : value;
  }

  Future<String> _saveBytes({
    required String name,
    required String mime,
    required Uint8List bytes,
  }) async {
    final location = await mediaChannel.invokeMethod<String>('saveBytes', {
      'name': name,
      'mime': mime,
      'bytes': bytes,
    });
    if (location == null || location.isEmpty) {
      throw StateError('Android did not return a saved file location.');
    }
    return location;
  }

  Future<void> _run(Future<String> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await action();
      if (!mounted) return;
      setState(() => _lastOutput = result);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'The offline media operation failed.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create this file: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createImage() async {
    await _run(() async {
      final bytes = await _renderArtwork(_title, _prompt);
      final location = await _saveBytes(
        name: 'bharat-${DateTime.now().millisecondsSinceEpoch}.png',
        mime: 'image/png',
        bytes: bytes,
      );
      if (mounted) setState(() => _imagePreview = bytes);
      return location;
    }, text('Image saved to Downloads/BharatAI.', 'इमेज Downloads/BharatAI में सेव हुई।'));
  }

  Future<void> _createVideo() async {
    await _run(() async {
      final location = await mediaChannel.invokeMethod<String>('createVideo', {
        'title': _title,
        'prompt': _prompt,
      });
      if (location == null || location.isEmpty) {
        throw StateError('Android did not return a saved video location.');
      }
      return location;
    }, text('Silent 5-second MP4 saved to Downloads/BharatAI.', 'बिना आवाज़ वाला 5-सेकंड MP4 Downloads/BharatAI में सेव हुआ।'));
  }

  Future<void> _createMusic() async {
    await _run(() async {
      final bytes = _makeMusicWav(_prompt);
      final location = await _saveBytes(
        name: 'bharat-music-${DateTime.now().millisecondsSinceEpoch}.wav',
        mime: 'audio/wav',
        bytes: bytes,
      );
      return location;
    }, text('Offline music loop saved as WAV.', 'ऑफ़लाइन संगीत WAV के रूप में सेव हुआ।'));
  }

  Future<void> _toggleRecording() async {
    if (_busy) return;
    try {
      if (!_recording) {
        final approved = await _confirmMicrophoneUse();
        if (approved != true) return;
        await mediaChannel.invokeMethod<bool>('startVoiceRecording');
        if (mounted) setState(() => _recording = true);
      } else {
        setState(() => _busy = true);
        final recording = await mediaChannel.invokeMapMethod<String, dynamic>('stopVoiceRecording');
        final localPath = recording?['localPath'] as String?;
        final download = recording?['download'] as String?;
        if (localPath == null || download == null) {
          throw StateError('The recording could not be saved.');
        }
        if (mounted) {
          setState(() {
            _recording = false;
            _voicePath = localPath;
            _lastOutput = download;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(text('Voice recording saved on this device.', 'आवाज़ की रिकॉर्डिंग इस डिवाइस पर सेव हुई।'))),
          );
        }
      }
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _recording = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Microphone access is not available.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _recording = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirmMicrophoneUse() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text('Microphone stays on this phone', 'माइक्रोफोन इसी फोन पर रहेगा')),
        content: Text(text(
          'BHARAT AI uses the microphone for your voice recording or on-device speech recognition only. Audio is not uploaded. The speech feature works only if Android has an offline recognition service installed.',
          'BHARAT AI माइक्रोफोन का उपयोग आपकी आवाज़ रिकॉर्ड करने या फोन पर speech पहचानने के लिए करता है। Audio upload नहीं होता। Speech फीचर तभी चलेगा जब Android में offline recognition service हो।',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(text('Cancel', 'रद्द करें')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(text('Continue', 'जारी रखें')),
          ),
        ],
      ),
    );
  }

  Future<void> _listenOffline() async {
    if (_busy || _recording) return;
    final approved = await _confirmMicrophoneUse();
    if (approved != true) return;
    setState(() => _busy = true);
    try {
      final phrase = await mediaChannel.invokeMethod<String>('listenOffline', {
        'language': widget.isHindi ? 'hi-IN' : 'en-IN',
      });
      if (phrase == null || phrase.trim().isEmpty) {
        throw StateError('No speech was recognized.');
      }
      if (!mounted) return;
      _promptController.text = phrase;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text('Offline voice command added to your idea.', 'ऑफ़लाइन voice command आपके आइडिया में जोड़ दिया।'))),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'On-device speech recognition is unavailable.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _mixVoiceAndMusic() async {
    final voicePath = _voicePath;
    if (voicePath == null) return;
    await _run(() async {
      final voiceBytes = await mediaChannel.invokeMethod<Uint8List>(
        'readLocalFile',
        {'path': voicePath},
      );
      if (voiceBytes == null) throw StateError('Could not read the local voice recording.');
      final musicBytes = _makeMusicWav(_prompt);
      final mixed = _mixWav(voiceBytes, musicBytes);
      return _saveBytes(
        name: 'bharat-mix-${DateTime.now().millisecondsSinceEpoch}.wav',
        mime: 'audio/wav',
        bytes: mixed,
      );
    }, text('Voice and music mix saved as WAV.', 'आवाज़ और संगीत का मिक्स WAV में सेव हुआ।'));
  }

  Future<Uint8List> _renderArtwork(String title, String prompt) async {
    const width = 1080;
    const height = 1350;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final bounds = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final seed = prompt.toLowerCase();
    final background = seed.contains('night') || seed.contains('रात')
        ? const [Color(0xFF121D3A), Color(0xFF2E4566)]
        : seed.contains('forest') || seed.contains('nature') || seed.contains('जंगल')
            ? const [Color(0xFF13564C), Color(0xFF83AE73)]
            : const [Color(0xFF17233E), Color(0xFFED9A57)];
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(width.toDouble(), height.toDouble()),
        background,
      );
    canvas.drawRect(bounds, paint);

    final random = math.Random(prompt.hashCode);
    for (var index = 0; index < 38; index++) {
      final radius = 4 + random.nextDouble() * 14;
      final x = random.nextDouble() * width;
      final y = random.nextDouble() * height * .48;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withValues(alpha: .12 + random.nextDouble() * .28),
      );
    }

    final horizon = height * .61;
    final sunPaint = Paint()..color = const Color(0xFFF6CF8A);
    canvas.drawCircle(Offset(width * .72, horizon - 90), 105, sunPaint);

    final distantHill = Path()
      ..moveTo(0, horizon + 60)
      ..quadraticBezierTo(width * .28, horizon - 100, width * .54, horizon + 30)
      ..quadraticBezierTo(width * .77, horizon + 100, width.toDouble(), horizon - 5)
      ..lineTo(width.toDouble(), height.toDouble())
      ..lineTo(0, height.toDouble())
      ..close();
    canvas.drawPath(distantHill, Paint()..color = const Color(0xFF315C60));

    final foregroundHill = Path()
      ..moveTo(0, horizon + 195)
      ..quadraticBezierTo(width * .34, horizon + 45, width * .62, horizon + 175)
      ..quadraticBezierTo(width * .82, horizon + 268, width.toDouble(), horizon + 130)
      ..lineTo(width.toDouble(), height.toDouble())
      ..lineTo(0, height.toDouble())
      ..close();
    canvas.drawPath(foregroundHill, Paint()..color = const Color(0xFF1F665B));

    _drawPosterText(canvas, 'BHARAT AI  •  OFFLINE ART', 64, 112, 28, Colors.white70);
    _drawPosterText(canvas, title, 64, height * .75, 66, Colors.white, maxLines: 2);
    _drawPosterText(canvas, prompt, 64, height * .84, 34, Colors.white70, maxLines: 3);
    _drawPosterText(canvas, 'CREATE WITHOUT LIMITS', 64, height - 76, 22, Colors.white54);

    final image = await recorder.endRecording().toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) throw StateError('Image encoding failed.');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  void _drawPosterText(
    Canvas canvas,
    String content,
    double x,
    double y,
    double fontSize,
    Color color, {
    int maxLines = 1,
  }) {
    final paragraph = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        fontFamily: 'sans-serif',
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        maxLines: maxLines,
        ellipsis: '…',
      ),
    )
      ..pushStyle(ui.TextStyle(color: color))
      ..addText(content);
    final rendered = paragraph.build()
      ..layout(ui.ParagraphConstraints(width: 940));
    canvas.drawParagraph(rendered, Offset(x, y));
  }

  Uint8List _makeMusicWav(String idea) {
    const sampleRate = 44100;
    const seconds = 8;
    const samples = sampleRate * seconds;
    final output = ByteData(44 + samples * 2);
    output.setUint8(0, 0x52);
    output.setUint8(1, 0x49);
    output.setUint8(2, 0x46);
    output.setUint8(3, 0x46);
    output.setUint32(4, 36 + samples * 2, Endian.little);
    output.setUint8(8, 0x57);
    output.setUint8(9, 0x41);
    output.setUint8(10, 0x56);
    output.setUint8(11, 0x45);
    output.setUint8(12, 0x66);
    output.setUint8(13, 0x6d);
    output.setUint8(14, 0x74);
    output.setUint8(15, 0x20);
    output.setUint32(16, 16, Endian.little);
    output.setUint16(20, 1, Endian.little);
    output.setUint16(22, 1, Endian.little);
    output.setUint32(24, sampleRate, Endian.little);
    output.setUint32(28, sampleRate * 2, Endian.little);
    output.setUint16(32, 2, Endian.little);
    output.setUint16(34, 16, Endian.little);
    output.setUint8(36, 0x64);
    output.setUint8(37, 0x61);
    output.setUint8(38, 0x74);
    output.setUint8(39, 0x61);
    output.setUint32(40, samples * 2, Endian.little);

    const notes = [261.63, 329.63, 392.0, 329.63, 293.66, 349.23, 440.0, 349.23];
    final offset = 44;
    for (var index = 0; index < samples; index++) {
      final step = (index ~/ (sampleRate ~/ 2)) % notes.length;
      final timeInNote = (index % (sampleRate ~/ 2)) / sampleRate;
      final frequency = notes[(step + idea.hashCode.abs() % notes.length) % notes.length];
      final attack = math.min(1.0, timeInNote / .035);
      final release = math.min(1.0, (0.5 - timeInNote) / .07);
      final envelope = math.max(0.0, math.min(attack, release));
      final phase = 2 * math.pi * frequency * timeInNote;
      final tone = math.sin(phase) * .55 +
          math.sin(phase * 2) * .18 +
          math.sin(phase * 3) * .08;
      final value = (tone * envelope * .25 * 32767).round().clamp(-32768, 32767).toInt();
      output.setInt16(offset + index * 2, value, Endian.little);
    }
    return output.buffer.asUint8List();
  }

  Uint8List _mixWav(Uint8List voice, Uint8List music) {
    if (voice.length < 46 || music.length < 46) {
      throw StateError('Voice or music audio is too short to mix.');
    }
    if (String.fromCharCodes(voice.sublist(0, 4)) != 'RIFF' ||
        String.fromCharCodes(music.sublist(0, 4)) != 'RIFF') {
      throw StateError('The local voice recording is not valid WAV audio.');
    }
    final voiceSamples = ByteData.sublistView(voice);
    final musicSamples = ByteData.sublistView(music);
    final voiceCount = (voice.length - 44) ~/ 2;
    final musicCount = (music.length - 44) ~/ 2;
    if (voiceCount <= 0 || musicCount <= 0) throw StateError('There is no audio to mix.');
    final mixed = ByteData(44 + voiceCount * 2);
    mixed.buffer.asUint8List().setRange(0, 44, voice);
    for (var index = 0; index < voiceCount; index++) {
      final voiceSample = voiceSamples.getInt16(44 + index * 2, Endian.little) * .78;
      final musicSample = musicSamples.getInt16(44 + (index % musicCount) * 2, Endian.little) * .26;
      mixed.setInt16(
        44 + index * 2,
        (voiceSample + musicSample).round().clamp(-32768, 32767).toInt(),
        Endian.little,
      );
    }
    mixed.setUint32(4, mixed.lengthInBytes - 8, Endian.little);
    mixed.setUint32(40, voiceCount * 2, Endian.little);
    return mixed.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _busy || _recording;
    return Scaffold(
      appBar: AppBar(
        title: Text(text('Offline creative tools', 'ऑफ़लाइन क्रिएटिव टूल')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7F1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              text(
                'Everything here runs on your phone. The image and short video are illustrated templates, the music is synthesized tones (not instruments), and voice recording is your own microphone recording. Nothing is uploaded.',
                'यहाँ सब कुछ आपके फोन पर चलता है। इमेज और छोटा वीडियो चित्रित टेम्पलेट हैं, संगीत synthesized tones है (असली वाद्य नहीं), और आवाज़ आपके माइक्रोफोन की रिकॉर्डिंग है। कुछ भी upload नहीं होता।',
              ),
              style: const TextStyle(fontSize: 11, height: 1.55, color: Color(0xFF35664F)),
            ),
          ),
          const SizedBox(height: 17),
          TextField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: text('Title', 'शीर्षक'),
              hintText: text('A monsoon evening', 'मानसून की शाम'),
            ),
          ),
          const SizedBox(height: 11),
          TextField(
            controller: _promptController,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              alignLabelWithHint: true,
              labelText: text('Describe your scene or mood', 'अपना दृश्य या मूड बताएं'),
              hintText: text('Sunset over the hills, calm and warm…', 'पहाड़ियों पर सूर्यास्त, शांत और गर्म…'),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: disabled ? null : _listenOffline,
            icon: const Icon(Icons.mic_none_rounded),
            label: Text(text('Speak idea (on-device only)', 'आइडिया बोलें (केवल फोन पर)')),
          ),
          const SizedBox(height: 16),
          _actionButton(
            label: text('Create illustrated PNG', 'चित्रित PNG बनाएं'),
            icon: Icons.image_outlined,
            onPressed: disabled ? null : _createImage,
          ),
          const SizedBox(height: 8),
          _actionButton(
            label: text('Create 5-second silent MP4', '5-सेकंड बिना आवाज़ वाला MP4 बनाएं'),
            icon: Icons.movie_creation_outlined,
            onPressed: disabled ? null : _createVideo,
          ),
          const SizedBox(height: 8),
          _actionButton(
            label: text('Create 8-second music loop (WAV)', '8-सेकंड संगीत loop (WAV) बनाएं'),
            icon: Icons.music_note_rounded,
            onPressed: disabled ? null : _createMusic,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _toggleRecording,
            icon: Icon(_recording ? Icons.stop_circle_outlined : Icons.mic_none_rounded),
            label: Text(_recording
                ? text('Stop and save voice', 'रोकें और आवाज़ सेव करें')
                : text('Record your voice on this phone', 'इस फोन पर अपनी आवाज़ रिकॉर्ड करें')),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: _recording ? Colors.red.shade700 : navy,
            ),
          ),
          if (_voicePath != null) ...[
            const SizedBox(height: 8),
            _actionButton(
              label: text('Mix your voice with generated music (WAV)', 'अपनी आवाज़ को संगीत के साथ मिक्स करें (WAV)'),
              icon: Icons.graphic_eq_rounded,
              onPressed: disabled ? null : _mixVoiceAndMusic,
            ),
          ],
          if (_busy) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_imagePreview != null) ...[
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(_imagePreview!, fit: BoxFit.cover),
            ),
          ],
          if (_lastOutput != null) ...[
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline, color: Color(0xFF379D76)),
                title: Text(text('Saved on your device', 'आपके डिवाइस पर सेव हुआ')),
                subtitle: SelectableText(
                  _lastOutput!,
                  style: const TextStyle(fontSize: 9),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            text(
              'No photorealistic AI video, instrument music, or synthetic human voice is included. Video exports are silent. Voice + music can be mixed into a WAV file; adding audio to an MP4 is not implemented. Voice recordings are limited to 2 minutes.',
              'Photorealistic AI video, वाद्य संगीत या synthetic human voice शामिल नहीं है। वीडियो बिना आवाज़ export होता है। Voice + music WAV में mix होता है; MP4 में audio नहीं जुड़ता। Voice recording 2 मिनट तक है।',
            ),
            style: const TextStyle(color: Color(0xFF8491A3), fontSize: 10, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        alignment: Alignment.centerLeft,
      ),
    );
  }
}
