import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF17233E);
const saffron = Color(0xFFEE8737);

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
    final titles = [
      text('Home', 'होम'),
      text('My projects', 'मेरे प्रोजेक्ट'),
      text('Downloads', 'डाउनलोड'),
      text('Settings', 'सेटिंग्स'),
    ];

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
                      'No exports yet. Generated downloads will appear here when AI services are connected.',
                      'अभी कोई एक्सपोर्ट नहीं है। AI सेवाएं जुड़ने पर डाउनलोड यहाँ दिखेंगे।',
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
        const SizedBox(height: 27),
        _sectionTitle(
          text('Create something', 'कुछ नया बनाएं'),
          text('Start with an idea and save a project draft.', 'आइडिया से शुरुआत करें और प्रोजेक्ट ड्राफ्ट सेव करें।'),
        ),
        const SizedBox(height: 12),
        _creationCard(
          title: text('AI video', 'AI वीडियो'),
          subtitle: text('Bring your scenes to life', 'अपने दृश्य को कहानी बनाएं'),
          icon: Icons.play_circle_outline_rounded,
          tone: const Color(0xFFFFF0E4),
          iconColor: saffron,
          type: 'Video',
        ),
        const SizedBox(height: 9),
        _creationCard(
          title: text('AI music', 'AI संगीत'),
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
