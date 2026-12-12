// FixMyStreet — Report Issue ViewModel
// ponytail: report form state + submission logic

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/ward.dart';
import 'package:fixmycity/data/models/location.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/location_repository.dart';

class ReportIssueViewModel extends BaseViewModel {
  ReportIssueViewModel(this._issueRepository, this._locationRepository);
  final IssueRepository _issueRepository;
  final LocationRepository _locationRepository;

  IssueCategory _category = IssueCategory.roadFootpath;
  String _description = '';
  String? _photoPath;
  double? _latitude;
  double? _longitude;
  String? _address;
  String? _landmark;
  Ward? _ward;
  bool _locationLoading = false;
  String? _voiceNote;
  // Voice recording intentionally not implemented (no recorder bundled).
  // Kept for API compat; always false.
  final bool _isRecording = false;
  int _step = 0;

  int get step => _step;
  bool get canAdvanceStep {
    return switch (_step) {
      1 => _latitude != null && _longitude != null,
      _ => true,
    };
  }

  void nextStep() {
    if (!canAdvanceStep) return;
    if (_step < 2) _step++;
    notifyListeners();
  }

  void previousStep() {
    if (_step > 0) _step--;
    notifyListeners();
  }

  void goToStep(int s) {
    _step = s.clamp(0, 2);
    notifyListeners();
  }

  IssueCategory get category => _category;
  String get description => _description;
  String? get photoPath => _photoPath;
  String? get voiceNote => _voiceNote;
  bool get isRecording => _isRecording;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get address => _address;
  String? get landmark => _landmark;
  Ward? get ward => _ward;
  bool get locationLoading => _locationLoading;

  String get whatsappNumber => configWhatsappNumber;

  String get configWhatsappNumber {
    const defined = String.fromEnvironment('WHATSAPP_NUMBER');
    return defined;
  }

  bool get canSubmit =>
      _description.trim().isNotEmpty &&
      _latitude != null &&
      _longitude != null &&
      _ward != null;

  String? get validationError {
    if (_description.trim().isEmpty) return 'description_required';
    if (_latitude == null || _longitude == null) return 'location_required';
    if (_ward == null) return 'location_required';
    return null;
  }

  void setCategory(IssueCategory category) {
    _category = category;
    notifyListeners();
  }

  void setDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void setPhotoPath(String? path) {
    _photoPath = path;
    notifyListeners();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      setLoading(true);
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (file != null) {
        _photoPath = file.path;
        notifyListeners();
      }
    } finally {
      setLoading(false);
    }
  }

  Future<void> loadLocation() async {
    _locationLoading = true;
    notifyListeners();
    try {
      final position = await _locationRepository.getCurrentPosition();
      _latitude = position.latitude;
      _longitude = position.longitude;
      _ward = await _locationRepository.resolveWard(position);
      if (_ward != null) await _locationRepository.saveWard(_ward!);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    } finally {
      _locationLoading = false;
      notifyListeners();
    }
  }

  void setAddress(String value) => _address = value;
  void setLandmark(String value) => _landmark = value;
  void setVoiceNote(String? value) {
    _voiceNote = value;
    notifyListeners();
  }

  // Voice note: honest stub — no recorder bundled. UI must hide/disable
  // until a real recorder (e.g. `record` pkg) is integrated. See views.
  void toggleVoiceRecording() {
    setError('voice_unavailable');
    notifyListeners();
  }

  Future<void> submit() async {
    if (!canSubmit) {
      setError('Please complete all required fields.');
      return;
    }

    await runAsync(() async {
      final report = IssueReport(
        ticketId: _genTicketId(),
        category: _category,
        location: Location(
          latitude: _latitude!,
          longitude: _longitude!,
          address: _address,
          landmark: _landmark,
        ),
        description: _description,
        photoPath: _photoPath,
        ward: _ward,
        createdAt: DateTime.now(),
      );
      await _issueRepository.addIssue(report);
      setSuccess('Report submitted!');
      return report;
    });
  }

  static String _genTicketId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rand = (now ^ (now >> 7)) % 9000 + 1000;
    return 'FMS-$rand';
  }

  void clearForm() {
    _description = '';
    _photoPath = null;
    _address = null;
    _landmark = null;
    notifyListeners();
  }
}
