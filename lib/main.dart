// FixMyStreet — main app (citizen + officer in one, toggle via profile)
// ponytail: no provider, no routes, no build_runner — just setState, Navigator, PageView

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'config.dart';
import 'models.dart';
import 'storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await Storage.getInstance();
  await storage.seedIfEmpty();
  runApp(FixMyStreetApp(storage: storage));
}

/// App shell — holds storage, language, theme
class FixMyStreetApp extends StatefulWidget {
  const FixMyStreetApp({super.key, required this.storage});
  final Storage storage;

  @override
  State<FixMyStreetApp> createState() => _FixMyStreetAppState();
}

class _FixMyStreetAppState extends State<FixMyStreetApp> {
  String _lang = 'en';

  @override
  void initState() {
    super.initState();
    _lang = widget.storage.getLanguage();
  }

  void _setLang(String lang) {
    setState(() => _lang = lang);
    widget.storage.setLanguage(lang);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FixMyStreet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF137547),
          brightness: Brightness.light,
        ),
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFF6F8F7),
        cardColor: Colors.white,
        dividerColor: const Color(0xFFBEC9BF),
      ),
      home: CitizenShell(
        storage: widget.storage,
        lang: _lang,
        onLangChange: _setLang,
      ),
    );
  }
}

/// --- CITIZEN SHELL ---
class CitizenShell extends StatefulWidget {
  const CitizenShell({
    super.key,
    required this.storage,
    required this.lang,
    required this.onLangChange,
  });
  final Storage storage;
  final String lang;
  final void Function(String) onLangChange;

  @override
  State<CitizenShell> createState() => _CitizenShellState();
}

class _CitizenShellState extends State<CitizenShell> {
  int _tab = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTab(int i) {
    if (i == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ReportScreen(storage: widget.storage, lang: widget.lang),
        ),
      );
    } else {
      setState(() => _tab = i);
      _pageController.animateToPage(
        i > 2 ? i - 1 : i,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          HomeScreen(
            storage: widget.storage,
            lang: widget.lang,
            onLangChange: widget.onLangChange,
            onTabChange: (i) => _onTab(i),
          ),
          MapScreen(storage: widget.storage, lang: widget.lang),
          const SizedBox(),
          MyReportsScreen(storage: widget.storage, lang: widget.lang),
          ProfileScreen(
            storage: widget.storage,
            lang: widget.lang,
            onLangChange: widget.onLangChange,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: _onTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF137547),
        unselectedItemColor: const Color(0xFF6F7A70),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: tr('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map),
            label: tr('map'),
          ),
          BottomNavigationBarItem(icon: Container(), label: ''),
          BottomNavigationBarItem(
            icon: const Icon(Icons.assignment),
            label: tr('my_reports'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: tr('profile'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ReportScreen(storage: widget.storage, lang: widget.lang),
          ),
        ),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: const Color(0xFF0B2C4A),
        icon: const Icon(Icons.add),
        label: Text(
          tr('report_issue'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

/// --- HOME SCREEN ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.storage,
    required this.lang,
    required this.onLangChange,
    required this.onTabChange,
  });
  final Storage storage;
  final String lang;
  final void Function(String) onLangChange;
  final void Function(int) onTabChange;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CivicReport> _reports = [];
  UserProfile? _profile;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final reports = widget.storage.getReports();
    final profile = widget.storage.getProfile();
    setState(() {
      _reports = reports;
      _profile = profile;
      _offline = reports.any((r) => r.syncedAt == null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    final criticalNearby = _reports
        .where(
          (r) =>
              r.severityLevel == SeverityLevel.critical &&
              r.status != Status.resolved,
        )
        .take(3)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        elevation: 1,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('app_title'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const Text(
              'Ward 12',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () =>
                widget.onLangChange(widget.lang == 'en' ? 'hi' : 'en'),
            icon: const Icon(Icons.translate, size: 18),
            label: Text(
              widget.lang == 'en' ? 'EN | हिंदी' : 'हिंदी | EN',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {},
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            if (_offline)
              Card(
                color: const Color(0xFFEAF1FF),
                child: ListTile(
                  leading: const Icon(
                    Icons.cloud_off,
                    color: Color(0xFF456081),
                  ),
                  title: Text(
                    tr('pending_count'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: TextButton(
                    onPressed: () => widget.onTabChange(3),
                    child: Text(tr('view')),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportScreen(
                      storage: widget.storage,
                      lang: widget.lang,
                    ),
                  ),
                ),
                icon: const Icon(Icons.add_circle, size: 26),
                label: Text(
                  tr('report_issue'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  foregroundColor: const Color(0xFF0B2C4A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.stars,
                    label: tr('points'),
                    value: '${_profile?.points ?? 0}',
                    color: const Color(0xFF137547),
                    onTap: () => widget.onTabChange(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle,
                    label: tr('issues_resolved'),
                    value:
                        '${_reports.where((r) => r.status == Status.resolved).length}',
                    color: const Color(0xFF43A047),
                    onTap: () => widget.onTabChange(3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('critical_issues_near'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onTabChange(1),
                  child: Text('${tr('see_map')} →'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...criticalNearby.map(
              (r) => _IssueCard(
                report: r,
                lang: widget.lang,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => IssueDetailScreen(
                      report: r,
                      storage: widget.storage,
                      lang: widget.lang,
                    ),
                  ),
                ),
              ),
            ),
            if (criticalNearby.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      tr('no_critical_nearby'),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              'Ward 12',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    ),
  );
}

class _IssueCard extends StatelessWidget {
  const _IssueCard({
    required this.report,
    required this.lang,
    required this.onTap,
  });
  final CivicReport report;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sevColor = _sevColor(report.severityLevel);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  report.photoPath,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(width: 64, height: 64, color: Colors.grey[200]),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.category.label,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          report.ticketId,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    Text(
                      report.address,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Chip(
                          label: Text(
                            '${_sevLabel(report.severityLevel, lang)} • ${report.severityScore}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: sevColor.withValues(alpha: 0.15),
                          side: BorderSide(color: sevColor),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(
                            _statusLabel(report.status, lang),
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: _statusColor(
                            report.status,
                          ).withValues(alpha: 0.15),
                          side: BorderSide(color: _statusColor(report.status)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// --- REPORT SCREEN ---
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.storage, required this.lang});
  final Storage storage;
  final String lang;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _picker = ImagePicker();
  XFile? _photo;
  String _address = 'Connaught Place, New Delhi';
  Category _category = Category.pothole;
  String _description = '';
  int _step = 0;
  bool _loading = false;

  static const _locations = [
    'Connaught Place, New Delhi',
    'Janpath Lane, Ward 12',
    'Barakhamba Rd, New Delhi',
  ];
  int _locIdx = 0;

  @override
  void initState() {
    super.initState();
    _loadDraft();
    _getLocation();
  }

  Future<void> _loadDraft() async {
    final draft = widget.storage.getDraft();
    if (draft != null) {
      setState(() {
        _address = draft['address'] as String? ?? _address;
        _category = Category.values.byName(
          draft['category'] as String? ?? 'pothole',
        );
        _description = draft['description'] as String? ?? '';
        _locIdx = draft['locIdx'] as int? ?? 0;
      });
    }
  }

  Future<void> _getLocation() async {
    final perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }
    try {
      await Geolocator.getCurrentPosition();
    } catch (_) {}
  }

  void _saveDraft() {
    widget.storage.saveDraft({
      'address': _address,
      'category': _category.name,
      'description': _description,
      'locIdx': _locIdx,
    });
  }

  Future<void> _pickImage(ImageSource src) async {
    final x = await _picker.pickImage(
      source: src,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (x != null) {
      setState(() => _photo = x);
      _saveDraft();
    }
  }

  void _nextStep() {
    if (_step == 0 && _photo == null) return;
    _saveDraft();
    setState(() => _step = (_step + 1).clamp(0, 2));
  }

  Future<void> _submit() async {
    if (_photo == null) return;
    setState(() => _loading = true);

    final report = CivicReport(
      ticketId: generateTicketId(),
      category: _category,
      lat: 28.6315,
      lng: 77.2167,
      address: _address,
      photoPath: _photo!.path,
      description: _description,
      nearLandmark: true,
      createdAt: DateTime.now(),
    );
    report.recomputeSeverity(demoLandmarks);

    await widget.storage.addReport(report);
    await widget.storage.addPoints(10);
    await widget.storage.clearDraft();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SuccessScreen(
          report: report,
          lang: widget.lang,
          storage: widget.storage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(tr('report_issue')),
      ),
      body: Stepper(
        currentStep: _step,
        onStepContinue: _step == 2 ? _submit : _nextStep,
        onStepCancel: _step > 0
            ? () => setState(() => _step--)
            : () => Navigator.pop(context),
        controlsBuilder: (ctx, details) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              FilledButton(
                onPressed: _loading ? null : details.onStepContinue,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(tr('submit_report')),
              ),
              if (_step > 0)
                TextButton(
                  onPressed: details.onStepCancel,
                  child: Text(tr('back')),
                ),
            ],
          ),
        ),
        steps: [
          Step(
            title: Text(tr('take_photo')),
            content: Column(
              children: [
                if (_photo != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_photo!.path),
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera),
                        label: Text(tr('take_photo')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: Text(tr('gallery')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            isActive: _step >= 0,
          ),
          Step(
            title: Text(tr('location')),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('location'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFF137547)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _address,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _locIdx = (_locIdx + 1) % _locations.length;
                    _address = _locations[_locIdx];
                    _saveDraft();
                  }),
                  icon: const Icon(Icons.edit_location_alt),
                  label: Text(tr('change_location')),
                ),
              ],
            ),
            isActive: _step >= 1,
          ),
          Step(
            title: Text(tr('select_category')),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('select_category'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: Category.values
                      .map(
                        (c) => ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_iconFromName(c.icon), size: 18),
                              const SizedBox(width: 6),
                              Text(c.label),
                            ],
                          ),
                          selected: _category == c,
                          onSelected: (_) => setState(() {
                            _category = c;
                            _saveDraft();
                          }),
                          selectedColor: const Color(
                            0xFF137547,
                          ).withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            color: _category == c
                                ? const Color(0xFF137547)
                                : Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    labelText: tr('describe_optional'),
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  onChanged: (v) => _description = v,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _sevColor(
                      _computeSeverity(_category),
                    ).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _sevColor(_computeSeverity(_category)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('ai_severity'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Chip(
                        label: Text(
                          '${_sevLabel(_computeSeverity(_category), widget.lang)} • ${_computeScore(_category)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: _sevColor(_computeSeverity(_category)),
                        labelStyle: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            isActive: _step >= 2,
          ),
        ],
      ),
    );
  }

  int _computeScore(Category c) => c.baseScore + 15;
  SeverityLevel _computeSeverity(Category c) {
    final s = _computeScore(c);
    return SeverityLevel.values.firstWhere(
      (l) => s >= l.threshold,
      orElse: () => SeverityLevel.low,
    );
  }
}

/// --- SUCCESS SCREEN ---
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({
    super.key,
    required this.report,
    required this.lang,
    required this.storage,
  });
  final CivicReport report;
  final String lang;
  final Storage storage;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                size: 80,
                color: Color(0xFF137547),
              ),
              const SizedBox(height: 16),
              Text(
                tr('ticket_submitted'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your report has been routed to the Ward 12 Municipal Engineer.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        tr('ticket_id'),
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        report.ticketId,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF137547),
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Chip(
                        label: Text(
                          '${_sevLabel(report.severityLevel, lang)} • ${report.severityScore}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: _sevColor(report.severityLevel),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(
                          '+10 pts earned',
                          style: const TextStyle(color: Color(0xFF137547)),
                        ),
                        backgroundColor: const Color(0xFFC1FFD4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  icon: const Icon(Icons.chat),
                  label: Text(tr('send_whatsapp')),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                  ),
                  onPressed: () => _launchWhatsApp(report, lang),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.map),
                  label: Text(tr('view_map')),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MapScreen(storage: storage, lang: lang),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => IssueDetailScreen(
                            report: report,
                            storage: storage,
                            lang: lang,
                          ),
                        ),
                      ),
                      child: Text(tr('track_report')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CitizenShell(
                            storage: storage,
                            lang: lang,
                            onLangChange: (_) {},
                          ),
                        ),
                        (r) => false,
                      ),
                      child: Text(tr('back_home')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchWhatsApp(CivicReport r, String lang) async {
    final msg =
        '''🚨 FixMyStreet Ticket ${r.ticketId}
Issue: ${r.category.label}
Severity: ${_sevLabel(r.severityLevel, lang)}
Location: https://maps.google.com/?q=${r.lat},${r.lng}
Reported by: Citizen
''';
    final uri = Uri.parse(
      'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(msg)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// --- MAP SCREEN ---
class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.storage, required this.lang});
  final Storage storage;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    final reports = storage.getReports();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Text(tr('map_view')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: tr('search_placeholder'),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida/ALJJyrALWa-QReMgkyMUnkIkZilbxvEI3-OcSdLIaii2CKilHHh3hoO86SOqa1OkkvOAgECSrEuyUc03upyHhFGIzxeTZSgSauv6MzJvDUtN_PEKn8TCaOlUO8mimlIeNplQuz6bJyqpxlUmL0LmEGhpnvQZXWQKVflaCXWNzWvKLpuqT2eAjliCivEP2sOJFIEPHkIRe7feiIJoMpbPn6Reup284-M-2ARHldiynD9wV0Dw0cZiFveN',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(label: tr('all'), selected: true),
                  _FilterChip(label: tr('mine')),
                  _FilterChip(
                    label: tr('critical'),
                    color: const Color(0xFFE53935),
                  ),
                  _FilterChip(
                    label: tr('resolved'),
                    color: const Color(0xFF43A047),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: 100,
            child: _MapPin(
              severity: SeverityLevel.critical,
              label: 'FMS-2841',
              onTap: () => _showSheet(
                context,
                reports.firstWhere((r) => r.ticketId == 'FMS-2841'),
                lang,
              ),
            ),
          ),
          Positioned(
            top: 280,
            right: 60,
            child: _MapPin(
              severity: SeverityLevel.critical,
              label: 'FMS-2832',
              onTap: () => _showSheet(
                context,
                reports.firstWhere((r) => r.ticketId == 'FMS-2832'),
                lang,
              ),
            ),
          ),
          Positioned(
            top: 380,
            left: 60,
            child: _MapPin(
              severity: SeverityLevel.medium,
              label: 'FMS-2837',
              onTap: () => _showSheet(
                context,
                reports.firstWhere((r) => r.ticketId == 'FMS-2837'),
                lang,
              ),
            ),
          ),
          Positioned(
            top: 420,
            right: 40,
            child: _MapPin(
              severity: SeverityLevel.low,
              label: 'FMS-2790',
              onTap: () => _showSheet(
                context,
                reports.firstWhere((r) => r.ticketId == 'FMS-2790'),
                lang,
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: 16,
            child: FloatingActionButton.small(
              onPressed: () {},
              backgroundColor: Colors.white,
              child: const Icon(Icons.my_location, color: Color(0xFF137547)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSheet(BuildContext context, CivicReport r, String lang) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _MapBottomSheet(report: r, lang: lang, storage: storage),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, this.selected = false, this.color});
  final String label;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: FilterChip(
      label: Text(label),
      selected: selected,
      selectedColor: (color ?? const Color(0xFF137547)).withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: selected ? (color ?? const Color(0xFF137547)) : Colors.black,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {},
    ),
  );
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.severity,
    required this.label,
    required this.onTap,
  });
  final SeverityLevel severity;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0B2C4A),
            fontFamily: 'monospace',
          ),
        ),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _sevColor(severity),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Center(
            child: Icon(
              _iconForSeverity(severity),
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    ),
  );
}

class _MapBottomSheet extends StatelessWidget {
  const _MapBottomSheet({
    super.key,
    required this.report,
    required this.lang,
    required this.storage,
  });
  final CivicReport report;
  final String lang;
  final Storage storage;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  report.photoPath,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.ticketId,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF137547),
                      ),
                    ),
                    Text(
                      '${report.category.label} • ${_sevLabel(report.severityLevel, lang)}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    Text(
                      report.address,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => IssueDetailScreen(
                    report: report,
                    storage: storage,
                    lang: lang,
                  ),
                ),
              ),
              child: Text(tr('view_details')),
            ),
          ),
        ],
      ),
    );
  }
}

/// --- ISSUE DETAIL ---
class IssueDetailScreen extends StatefulWidget {
  const IssueDetailScreen({
    super.key,
    required this.report,
    required this.storage,
    required this.lang,
  });
  final CivicReport report;
  final Storage storage;
  final String lang;

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    final r = widget.report;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Text(r.ticketId),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Chip(
              label: Text(
                '${_sevLabel(r.severityLevel, widget.lang)} • ${r.severityScore}',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
              backgroundColor: _sevColor(r.severityLevel),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(r.photoPath, height: 220, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  r.category.label,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  _statusLabel(r.status, widget.lang),
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: _statusColor(r.status).withValues(alpha: 0.15),
                side: BorderSide(color: _statusColor(r.status)),
              ),
            ],
          ),
          Text(
            'Reported ${_timeAgo(r.createdAt)} • Ward 12',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(r.address, style: const TextStyle(fontSize: 15)),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.open_in_new, size: 16),
                label: Text(tr('open_in_maps')),
              ),
            ],
          ),
          const Divider(height: 24),
          Card(
            color: const Color(0xFFC1FFD4).withValues(alpha: 0.3),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.groups, color: Color(0xFF137547)),
                      const SizedBox(width: 8),
                      Text(
                        '${r.confirmations} ${tr('people_confirmed')}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.thumb_up),
                      label: Text(
                        _confirmed
                            ? '${tr('confirmed')} (+5 pts added!)'
                            : '${tr('confirm_issue')}',
                      ),
                      onPressed: _confirmed
                          ? null
                          : () async {
                              setState(() {
                                _confirmed = true;
                                r.confirmations++;
                                r.recomputeSeverity(demoLandmarks);
                              });
                              await widget.storage.updateReport(r);
                              await widget.storage.addPoints(5);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('+5 points!')),
                              );
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr('status_timeline'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ..._buildTimeline(r, widget.lang),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareWhatsApp(r, widget.lang),
                  icon: const Icon(Icons.chat),
                  label: Text(tr('share_whatsapp')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.call),
                  label: Text(tr('call_officer')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTimeline(CivicReport r, String lang) {
    final steps = [
      (Status.submitted, 'Submitted', r.createdAt),
      (Status.verified, 'Verified', r.createdAt.add(const Duration(hours: 1))),
      (Status.assigned, 'Assigned', r.createdAt.add(const Duration(hours: 2))),
      (Status.inProgress, 'In Progress', r.updatedAt),
      (Status.resolved, 'Resolved', null),
    ];
    final currentIdx = steps.indexWhere((s) => s.$1 == r.status);
    return List.generate(steps.length, (i) {
      final (status, label, time) = steps[i];
      final done = i < currentIdx;
      final current = i == currentIdx;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: done || current
                        ? (status == Status.inProgress
                              ? const Color(0xFFF5C400)
                              : const Color(0xFF137547))
                        : Colors.grey[300],
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Center(
                    child: Icon(
                      done ? Icons.check : _iconForStatus(status),
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (i < steps.length - 1)
                  Container(
                    width: 2,
                    height: 40,
                    color: done || current
                        ? const Color(0xFF137547)
                        : Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: done || current
                              ? Colors.black
                              : Colors.grey[500],
                        ),
                      ),
                      if (current && status == Status.inProgress)
                        const SizedBox(width: 6)
                      else
                        const SizedBox(),
                      if (current && status == Status.inProgress)
                        const SizedBox(
                          width: 8,
                          height: 8,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFF5C400),
                          ),
                        ),
                    ],
                  ),
                  if (time != null)
                    Text(
                      _formatTime(time),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  if (i == 1)
                    Text(
                      'AI + ${r.confirmations} citizen confirmations',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  if (i == 2)
                    Text(
                      'Ward 12 Road Maintenance Crew #4',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  if (i == 3)
                    Text(
                      'Crew dispatched to Connaught Place',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  if (i == 4)
                    Text(
                      'Awaiting completion photo',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _shareWhatsApp(CivicReport r, String lang) async {
    final msg =
        '''🚨 FixMyStreet Ticket ${r.ticketId}
Issue: ${r.category.label}
Severity: ${_sevLabel(r.severityLevel, lang)}
Location: https://maps.google.com/?q=${r.lat},${r.lng}
''';
    await launchUrl(
      Uri.parse(
        'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(msg)}',
      ),
      mode: LaunchMode.externalApplication,
    );
  }
}

/// --- MY REPORTS ---
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({
    super.key,
    required this.storage,
    required this.lang,
    this.initialTab = 0,
  });
  final Storage storage;
  final String lang;
  final int initialTab;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen>
    with TickerProviderStateMixin {
  int _tab = 0;
  late List<CivicReport> _all;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _all = widget.storage.getReports();
    _tabController = TabController(length: 3, vsync: this, initialIndex: _tab);
    _tabController.addListener(
      () => setState(() => _tab = _tabController.index),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    final active = _all
        .where((r) => r.status != Status.resolved && r.syncedAt != null)
        .toList();
    final resolved = _all.where((r) => r.status == Status.resolved).toList();
    final pending = _all.where((r) => r.syncedAt == null).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Text(tr('my_reports')),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ReportScreen(storage: widget.storage, lang: widget.lang),
              ),
            ),
            child: Text(tr('new'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFEBEFE8),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF137547),
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: const Color(0xFF137547),
              tabs: [
                Tab(text: tr('active')),
                Tab(text: tr('resolved')),
                Tab(
                  text:
                      '${tr('pending_sync')} ${pending.isNotEmpty ? '(${pending.length})' : ''}',
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                active.isEmpty
                    ? _empty(tr('no_active_reports'))
                    : ListView.builder(
                        itemCount: active.length,
                        itemBuilder: (_, i) => _ReportListTile(
                          report: active[i],
                          lang: widget.lang,
                          storage: widget.storage,
                        ),
                      ),
                resolved.isEmpty
                    ? _empty(tr('no_resolved_reports'))
                    : ListView.builder(
                        itemCount: resolved.length,
                        itemBuilder: (_, i) => _ReportListTile(
                          report: resolved[i],
                          lang: widget.lang,
                          storage: widget.storage,
                        ),
                      ),
                pending.isEmpty
                    ? _empty(tr('no_pending_reports'))
                    : ListView.builder(
                        itemCount: pending.length,
                        itemBuilder: (_, i) => _ReportListTile(
                          report: pending[i],
                          lang: widget.lang,
                          storage: widget.storage,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(String msg) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(msg, style: TextStyle(color: Colors.grey[600])),
    ),
  );
}

class _ReportListTile extends StatelessWidget {
  const _ReportListTile({
    required this.report,
    required this.lang,
    required this.storage,
  });
  final CivicReport report;
  final String lang;
  final Storage storage;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    final pts = report.status == Status.resolved ? 20 : 10;
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          report.photoPath,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        report.category.label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.address,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Chip(
                label: Text(
                  _statusLabel(report.status, lang),
                  style: const TextStyle(fontSize: 10),
                ),
                backgroundColor: _statusColor(
                  report.status,
                ).withValues(alpha: 0.15),
                side: BorderSide(color: _statusColor(report.status)),
                visualDensity: VisualDensity.compact,
              ),
              if (report.syncedAt == null)
                const SizedBox(width: 6)
              else
                const SizedBox(),
              if (report.syncedAt == null)
                const Icon(
                  Icons.hourglass_top,
                  size: 14,
                  color: Color(0xFFFF6B35),
                ),
            ],
          ),
        ],
      ),
      trailing: Text(
        '+$pts pts',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF137547),
        ),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              IssueDetailScreen(report: report, storage: storage, lang: lang),
        ),
      ),
    );
  }
}

/// --- PROFILE ---
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.storage,
    required this.lang,
    required this.onLangChange,
  });
  final Storage storage;
  final String lang;
  final void Function(String) onLangChange;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile _profile = UserProfile();
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async =>
      setState(() => _profile = widget.storage.getProfile());

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Text(tr('profile')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0B2C4A),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: NetworkImage(
                    'https://lh3.googleusercontent.com/aida/ALJJyrC_VW_xRIOxAgZz5TAhAVQkCVfSwNTBHKlcbHLXyAvKJ3Q_ewINRMeIDfj9YM2lis3ykWp5Ii1GkX7-GLVb1GVda9b2WG456Aji3M-hsjKNAhBBWpb47Qnwz1ZYgaRRkfgrzo7bGolGbr47dZUZwp27oZSKH09gidYnvghu46Lh73_OC3T3w30VJrsLKAyseFLcS0BOndpwuk24r3Ko-tbbU5SRATxm99RyNZ2XwYUDPWE4Xh9Vrw',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _profile.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        children: [
                          Chip(
                            label: Text(
                              'Ward Champion',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                            backgroundColor: const Color(0xFF137547),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_profile.points} ${tr('points')}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFC1FFD4),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr('badges'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Badge(
                icon: Icons.flag,
                label: 'First Report',
                earned: _profile.badges.contains('first_report'),
                color: const Color(0xFF137547),
              ),
              _Badge(
                icon: Icons.visibility,
                label: 'Road Watcher',
                earned: _profile.badges.contains('road_watcher'),
                color: const Color(0xFFFF6B35),
              ),
              _Badge(
                icon: Icons.lock,
                label: 'Verifier',
                earned: false,
                color: Colors.grey,
              ),
              _Badge(
                icon: Icons.lock,
                label: '500 Club',
                earned: false,
                color: Colors.grey,
              ),
              _Badge(
                icon: Icons.lock,
                label: 'Water Saver',
                earned: false,
                color: Colors.grey,
              ),
              _Badge(
                icon: Icons.lock,
                label: 'Ward #1',
                earned: false,
                color: Colors.grey,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            tr('leaderboard'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ..._leaderboard().asMap().entries.map(
            (e) => _LeaderboardTile(
              rank: e.key + 1,
              name: e.value.$1,
              points: e.value.$2,
              isMe: e.value.$1 == _profile.name,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(tr('language')),
                  trailing: Text(
                    widget.lang == 'en' ? 'EN | हिंदी' : 'हिंदी | EN',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF137547),
                    ),
                  ),
                  onTap: () =>
                      widget.onLangChange(widget.lang == 'en' ? 'hi' : 'en'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.swap_horiz),
                  title: Text(
                    tr('switch_officer'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0B2C4A),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OfficerShell(
                        storage: widget.storage,
                        lang: widget.lang,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_sync),
                  title: Text(tr('pending_sync')),
                  trailing: Text(
                    '${widget.storage.getPendingSync().length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF6B35),
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyReportsScreen(
                        storage: widget.storage,
                        lang: widget.lang,
                        initialTab: 2,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt, color: Colors.red),
                  title: Text(
                    tr('reset_demo'),
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    await widget.storage.resetAll();
                    _load();
                    if (!mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(tr('reset_done'))));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<(String, int)> _leaderboard() => [
    ('Ananya Verma', 510),
    ('Vikramaditya Rao', 425),
    (_profile.name, _profile.points),
    ('Meera Nair', 290),
    ('Kabir Malhotra', 245),
  ];
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.earned,
    required this.color,
  });
  final IconData icon;
  final String label;
  final bool earned;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 88,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: earned ? color.withValues(alpha: 0.15) : Colors.grey[100],
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: earned ? color : Colors.grey[300]!),
    ),
    child: Column(
      children: [
        Icon(icon, color: earned ? color : Colors.grey, size: 28),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: earned ? color : Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({
    required this.rank,
    required this.name,
    required this.points,
    required this.isMe,
  });
  final int rank;
  final String name;
  final int points;
  final bool isMe;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: isMe
          ? const Color(0xFFC1FFD4).withValues(alpha: 0.5)
          : Colors.grey[50],
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: isMe ? const Color(0xFF137547) : Colors.transparent,
      ),
    ),
    child: Row(
      children: [
        Text(
          '$rank',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: rank == 1
                ? const Color(0xFFF5C400)
                : (isMe ? const Color(0xFF137547) : Colors.grey[600]),
          ),
        ),
        const SizedBox(width: 12),
        if (rank == 1)
          const Icon(Icons.emoji_events, color: Color(0xFFF5C400), size: 20)
        else
          const SizedBox(width: 20),
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isMe ? const Color(0xFF137547) : Colors.black,
            ),
          ),
        ),
        Text(
          '$points pts',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isMe ? const Color(0xFF137547) : Colors.grey[600],
          ),
        ),
      ],
    ),
  );
}

/// --- OFFICER SHELL ---
class OfficerShell extends StatefulWidget {
  const OfficerShell({super.key, required this.storage, required this.lang});
  final Storage storage;
  final String lang;

  @override
  State<OfficerShell> createState() => _OfficerShellState();
}

class _OfficerShellState extends State<OfficerShell> {
  int _tab = 0;
  late final PageController _pc;
  @override
  void initState() {
    super.initState();
    _pc = PageController();
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Text(tr('officer_dashboard')),
            const SizedBox(width: 8),
            Chip(
              label: Text(
                tr('officer_mode'),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              backgroundColor: const Color(0xFFFF6B35),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              tr('citizen_mode'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: PageView(
        controller: _pc,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          OfficerDashboardScreen(storage: widget.storage, lang: widget.lang),
          MapScreen(storage: widget.storage, lang: widget.lang),
          OfficerQueueScreen(storage: widget.storage, lang: widget.lang),
          ProfileScreen(
            storage: widget.storage,
            lang: widget.lang,
            onLangChange: (_) {},
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) {
          setState(() => _tab = i);
          _pc.animateToPage(
            i,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF137547),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: tr('dashboard'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map),
            label: tr('map'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: tr('queue'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: tr('profile'),
          ),
        ],
      ),
    );
  }
}

/// --- OFFICER DASHBOARD ---
class OfficerDashboardScreen extends StatelessWidget {
  const OfficerDashboardScreen({
    super.key,
    required this.storage,
    required this.lang,
  });
  final Storage storage;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    final reports = storage.getReports();
    final total = reports.length;
    final resolved = reports.where((r) => r.status == Status.resolved).length;
    final avgHours =
        reports.where((r) => r.status == Status.resolved).isNotEmpty
        ? (reports
                      .where((r) => r.status == Status.resolved)
                      .map((r) => r.updatedAt.difference(r.createdAt).inHours)
                      .reduce((a, b) => a + b) /
                  reports.where((r) => r.status == Status.resolved).length)
              .round()
        : 0;
    final breaches = reports
        .where(
          (r) =>
              r.severityLevel == SeverityLevel.critical &&
              r.status != Status.resolved &&
              DateTime.now().difference(r.createdAt).inHours > 48,
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _StatBig(
              label: tr('total_received'),
              value: '$total',
              color: const Color(0xFF0B2C4A),
            ),
            _StatBig(
              label: tr('resolved_pct'),
              value: total > 0 ? '${(resolved / total * 100).round()}%' : '0%',
              color: const Color(0xFF137547),
            ),
            _StatBig(
              label: tr('avg_fix_time'),
              value: '$avgHours hrs',
              color: const Color(0xFF0B2C4A),
            ),
            _StatBig(
              label: tr('sla_breaches'),
              value: '$breaches',
              color: const Color(0xFFE53935),
              isAlert: true,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          tr('priority_queue'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...(() {
          final q = reports.where((r) => r.status != Status.resolved).toList()
            ..sort((a, b) => b.severityScore.compareTo(a.severityScore));
          return q.map(
            (r) => _OfficerQueueTile(report: r, lang: lang, storage: storage),
          );
        })(),
      ],
    );
  }
}

class _StatBig extends StatelessWidget {
  const _StatBig({
    required this.label,
    required this.value,
    required this.color,
    this.isAlert = false,
  });
  final String label;
  final String value;
  final Color color;
  final bool isAlert;

  @override
  Widget build(BuildContext context) => Card(
    color: isAlert ? color.withValues(alpha: 0.15) : null,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: isAlert ? BorderSide(color: color, width: 2) : BorderSide.none,
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}

class _OfficerQueueTile extends StatelessWidget {
  const _OfficerQueueTile({
    required this.report,
    required this.lang,
    required this.storage,
  });
  final CivicReport report;
  final String lang;
  final Storage storage;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    final hoursWaiting = DateTime.now().difference(report.createdAt).inHours;
    final isBreach =
        report.severityLevel == SeverityLevel.critical && hoursWaiting > 48;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: isBreach
            ? BorderSide(color: const Color(0xFFE53935), width: 2)
            : BorderSide.none,
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            report.photoPath,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                report.category.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              report.ticketId,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.address,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: [
                Chip(
                  label: Text(
                    '${_sevLabel(report.severityLevel, lang)} • ${report.severityScore}',
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: _sevColor(
                    report.severityLevel,
                  ).withValues(alpha: 0.15),
                  side: BorderSide(color: _sevColor(report.severityLevel)),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    _statusLabel(report.status, lang),
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: _statusColor(
                    report.status,
                  ).withValues(alpha: 0.15),
                  side: BorderSide(color: _statusColor(report.status)),
                  visualDensity: VisualDensity.compact,
                ),
                if (isBreach)
                  Chip(
                    label: Text(
                      tr('sla_breach'),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: const Color(0xFFE53935),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OfficerIssueDetailScreen(
              report: report,
              storage: storage,
              lang: lang,
            ),
          ),
        ),
      ),
    );
  }
}

/// --- OFFICER QUEUE ---
class OfficerQueueScreen extends StatelessWidget {
  const OfficerQueueScreen({
    super.key,
    required this.storage,
    required this.lang,
  });
  final Storage storage;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, lang);
    final reports =
        storage.getReports().where((r) => r.status != Status.resolved).toList()
          ..sort((a, b) => b.severityScore.compareTo(a.severityScore));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Text(tr('queue')),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reports.length,
        itemBuilder: (_, i) =>
            _OfficerQueueTile(report: reports[i], lang: lang, storage: storage),
      ),
    );
  }
}

/// --- OFFICER ISSUE DETAIL ---
class OfficerIssueDetailScreen extends StatefulWidget {
  const OfficerIssueDetailScreen({
    super.key,
    required this.report,
    required this.storage,
    required this.lang,
  });
  final CivicReport report;
  final Storage storage;
  final String lang;

  @override
  State<OfficerIssueDetailScreen> createState() =>
      _OfficerIssueDetailScreenState();
}

class _OfficerIssueDetailScreenState extends State<OfficerIssueDetailScreen> {
  bool _hasAfterPhoto = false;
  @override
  Widget build(BuildContext context) {
    final tr = (String k) => trStr(k, widget.lang);
    final r = widget.report;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2C4A),
        foregroundColor: Colors.white,
        title: Text(r.ticketId),
        actions: [
          if (r.severityLevel == SeverityLevel.critical &&
              r.status != Status.resolved)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  tr('sla_breach'),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                backgroundColor: const Color(0xFFE53935),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.category.label,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          '${_sevLabel(r.severityLevel, widget.lang)} \u2022 ${r.severityScore}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                        backgroundColor: _sevColor(r.severityLevel),
                      ),
                    ],
                  ),
                  Text(
                    '${r.address} \u2022 waiting ${DateTime.now().difference(r.createdAt).inHours} hrs',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundImage: NetworkImage(
                          'https://lh3.googleusercontent.com/aida/ALJJyrC_VW_xRIOxAgZz5TAhAVQkCVfSwNTBHKlcbHLXyAvKJ3Q_ewINRMeIDfj9YM2lis3ykWp5Ii1GkX7-GLVb1GVda9b2WG456Aji3M-hsjKNAhBBWpb47Qnwz1ZYgaRRkfgrzo7bGolGbr47dZUZwp27oZSKH09gidYnvghu46Lh73_OC3T3w30VJrsLKAyseFLcS0BOndpwuk24r3Ko-tbbU5SRATxm99RyNZ2XwYUDPWE4Xh9Vrw',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rahul Sharma',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${r.confirmations} ${tr('people_confirmed')}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Chip(
                        label: Text(
                          _statusLabel(r.status, widget.lang),
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: _statusColor(
                          r.status,
                        ).withValues(alpha: 0.15),
                        side: BorderSide(color: _statusColor(r.status)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr('before_after'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        r.photoPath,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr('before'),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    _hasAfterPhoto
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              'https://lh3.googleusercontent.com/aida/ALJJyrB2Lc6du82tdr4K_DOWP3q27z_ZgZIUEW_AXS4fJ8T9DHN2Xx4y93TULp9771rDtQAD5M0R30QUeMiz53iwHx5J9hZ5or2rfT9JNKzRyt-bWfyjm3tPfzpDM67UagQ57RGKDmGI5Xbf1hwwd57Ns6GccPd2-b0ltO6nlHszvcnLk5wkp2M4Hm68wyx-gxmtX7bdqAJjxvxc1iMz_E7lIrWG9NGSfzYBtR-rnP4Syf_abtflVB4BBw',
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            height: 120,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.grey[300]!,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.add_a_photo,
                                    size: 32,
                                    color: Colors.grey,
                                  ),
                                  Text(
                                    tr('after_photo'),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    const SizedBox(height: 4),
                    Text(
                      tr('after'),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () {
              setState(() {
                r.status = Status.assigned;
                r.updatedAt = DateTime.now();
              });
              widget.storage.updateReport(r);
            },
            icon: const Icon(Icons.assignment_ind),
            label: Text(tr('assign_crew')),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () {
              setState(() {
                r.status = Status.inProgress;
                r.updatedAt = DateTime.now();
              });
              widget.storage.updateReport(r);
            },
            icon: const Icon(Icons.engineering),
            label: Text(tr('mark_progress')),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              foregroundColor: const Color(0xFFF5C400),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => setState(() => _hasAfterPhoto = true),
            icon: const Icon(Icons.photo_camera),
            label: Text(tr('upload_proof')),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
              foregroundColor: const Color(0xFF0B2C4A),
              minimumSize: const Size(double.infinity, 52),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _hasAfterPhoto
                ? () async {
                    setState(() {
                      r.status = Status.resolved;
                      r.resolutionPhotoPath =
                          'https://lh3.googleusercontent.com/aida/ALJJyrB2Lc6du82tdr4K_DOWP3q27z_ZgZIUEW_AXS4fJ8T9DHN2Xx4y93TULp9771rDtQAD5M0R30QUeMiz53iwHx5J9hZ5or2rfT9JNKzRyt-bWfyjm3tPfzpDM67UagQ57RGKDmGI5Xbf1hwwd57Ns6GccPd2-b0ltO6nlHszvcnLk5wkp2M4Hm68wyx-gxmtX7bdqAJjxvxc1iMz_E7lIrWG9NGSfzYBtR-rnP4Syf_abtflVB4BBw';
                      r.updatedAt = DateTime.now();
                    });
                    await widget.storage.updateReport(r);
                    await widget.storage.addPoints(20);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ticket resolved! Citizen +20 pts'),
                      ),
                    );
                    Navigator.pop(context);
                  }
                : null,
            icon: const Icon(Icons.check_circle),
            label: Text(tr('mark_resolved')),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF137547),
              minimumSize: const Size(double.infinity, 56),
            ),
          ),
        ],
      ),
    );
  }
}

/// --- HELPERS ---
IconData _iconFromName(String n) => switch (n) {
  'warning' => Icons.warning,
  'delete' => Icons.delete,
  'lightbulb' => Icons.lightbulb,
  'water_drop' => Icons.water_drop,
  'add_road' => Icons.add_road,
  'wc' => Icons.wc,
  'pets' => Icons.pets,
  _ => Icons.more_horiz,
};

IconData _iconForSeverity(SeverityLevel s) => switch (s) {
  SeverityLevel.critical => Icons.warning,
  SeverityLevel.high => Icons.priority_high,
  SeverityLevel.medium => Icons.remove,
  SeverityLevel.low => Icons.check_circle,
};

IconData _iconForStatus(Status s) => switch (s) {
  Status.submitted => Icons.send,
  Status.verified => Icons.verified,
  Status.assigned => Icons.assignment_ind,
  Status.inProgress => Icons.engineering,
  Status.resolved => Icons.check_circle,
};

Color _sevColor(SeverityLevel s) => Color(s.color);
Color _statusColor(Status s) => switch (s) {
  Status.submitted => const Color(0xFF6F7A70),
  Status.verified => const Color(0xFF137547),
  Status.assigned => const Color(0xFF456081),
  Status.inProgress => const Color(0xFFF5C400),
  Status.resolved => const Color(0xFF43A047),
};

String _statusLabel(Status s, String lang) => switch (s) {
  Status.submitted => trStr('submitted', lang),
  Status.verified => trStr('verified', lang),
  Status.assigned => trStr('assigned', lang),
  Status.inProgress => trStr('in_progress', lang),
  Status.resolved => trStr('resolved', lang),
};

String _sevLabel(SeverityLevel s, String lang) => switch (s) {
  SeverityLevel.critical => trStr('severity_critical', lang),
  SeverityLevel.high => trStr('severity_high', lang),
  SeverityLevel.medium => trStr('severity_medium', lang),
  SeverityLevel.low => trStr('severity_low', lang),
};

String trStr(String key, String lang) =>
    strings[lang]?[key] ?? strings['en']![key] ?? key;

String _timeAgo(DateTime dt) {
  final d = DateTime.now().difference(dt);
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  return '${d.inDays}d ago';
}

String _formatTime(DateTime dt) =>
    '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
