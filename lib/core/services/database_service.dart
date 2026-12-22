import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/course_enrollment_model.dart';
import '../models/course_material_model.dart';
import '../models/course_model.dart';
import '../models/submission_model.dart';
import '../models/syllabus_model.dart';
import '../utils/network_image_cache.dart';
import 'auth_service.dart';

part 'database_service_courses.dart';
part 'database_service_materials.dart';
part 'database_service_submissions.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static DatabaseService get instance => _instance;

  /// Cache is isolated per authenticated user to prevent data leaking to the
  /// next account used on the same device. The demo namespace is only used
  /// when Supabase has deliberately not been configured.
  String get _cacheNamespace =>
      SupabaseConfig.client?.auth.currentUser?.id ?? 'local_demo';
  String get _prefKeySubmittedKeys => 'elearning_${_cacheNamespace}_submitted_keys';
  String get _prefKeySubmissions => 'elearning_${_cacheNamespace}_submissions_json';
  String get _prefKeyMaterials => 'elearning_${_cacheNamespace}_materials_by_course';
  String get _prefKeyReadNotifications => 'elearning_${_cacheNamespace}_read_notifications';

  SharedPreferences? _prefs;
  StreamSubscription<List<Map<String, dynamic>>>? _submissionsSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _materialsSubscription;
  Future<List<CourseModel>>? _inFlightCoursesFetch;
  Future<List<CourseEnrollmentModel>>? _inFlightEnrollmentsFetch;
  Future<void>? _inFlightMaterialsFetch;
  Future<void>? _inFlightSubmissionsFetch;
  bool _hasLoadedMaterials = false;
  final Set<String> _loadedMaterialCourseCodes = {};
  final Map<String, Map<String, dynamic>> _profileByUserId = {};

  bool hasMaterialsLoadedForCourse(String courseCode) {
    final cleanCode = courseCode.trim().toUpperCase();
    return _hasLoadedMaterials || _loadedMaterialCourseCodes.contains(cleanCode);
  }

  DatabaseService._internal() {
    _initSubmissions();
    _initPreferences();
  }

  /// Explicit async initializer for early startup
  static Future<void> init() async {
    await _instance._initPreferences();
  }

  /// Rebinds in-memory/cache state after a successful account switch.
  Future<void> reloadForCurrentUser() async {
    _inFlightCoursesFetch = null;
    _inFlightEnrollmentsFetch = null;
    _inFlightMaterialsFetch = null;
    _inFlightSubmissionsFetch = null;
    _hasLoadedMaterials = false;
    _loadedMaterialCourseCodes.clear();
    _profileByUserId.clear();
    _submittedKeys.clear();
    _submissions.clear();
    if (SupabaseConfig.client == null) {
      _submissions.addAll(SubmissionModel.dummySubmissions);
    }
    _materialsByCourse.clear();
    _courseMaterialsByCourse.clear();
    _enrollments.clear();
    _readNotificationIds.clear();
    _activeScreenNotificationIds = null;
    await _initPreferences();
    _attachSupabaseRealtime();
    if (SupabaseConfig.client?.auth.currentUser != null) {
      await Future.wait([
        _fetchSupabaseSubmissions(),
        _fetchSupabaseMaterials(),
        fetchMyEnrollments(),
      ]);
    }
    _notifySubmissionsChanged();
    _notifyMaterialsChanged();
    _notifyEnrollmentsChanged();
  }

  // In-memory repositories & reactive broadcast streams
  final List<SubmissionModel> _submissions = [];
  late final StreamController<List<SubmissionModel>> _submissionsController =
      StreamController<List<SubmissionModel>>.broadcast();
  Stream<List<SubmissionModel>> get submissionsStream => _submissionsController.stream;
  List<SubmissionModel> get currentSubmissions => List.unmodifiable(_submissions);

  final Map<String, List<SyllabusModel>> _materialsByCourse = {};
  final Map<String, List<CourseMaterialModel>> _courseMaterialsByCourse = {};
  late final StreamController<Map<String, List<SyllabusModel>>> _materialsController =
      StreamController<Map<String, List<SyllabusModel>>>.broadcast();
  Stream<Map<String, List<SyllabusModel>>> get materialsStream => _materialsController.stream;

  final List<CourseEnrollmentModel> _enrollments = [];
  late final StreamController<List<CourseEnrollmentModel>> _enrollmentsController =
      StreamController<List<CourseEnrollmentModel>>.broadcast();
  Stream<List<CourseEnrollmentModel>> get enrollmentsStream => _enrollmentsController.stream;
  List<CourseEnrollmentModel> get currentEnrollments => List.unmodifiable(_enrollments);

  // Persistent tracking sets & unread notification counter
  final Set<String> _submittedKeys = {};
  final Set<String> _readNotificationIds = {};
  Set<String>? _activeScreenNotificationIds;
  final ValueNotifier<int> unreadNotificationCountNotifier = ValueNotifier<int>(3);

  static bool isValidCourseHeaderUri(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('data:image/png;') ||
        lower.startsWith('data:image/jpeg;') ||
        lower.startsWith('data:image/jpg;')) {
      return true;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https'))) {
      return false;
    }
    final path = uri.path.toLowerCase();
    return path.endsWith('.png') || path.endsWith('.jpg') || path.endsWith('.jpeg');
  }

  static void validateCourseHeaderFile(Uint8List bytes, String fileName) {
    final lowerName = fileName.trim().toLowerCase();
    final isPng = lowerName.endsWith('.png');
    final isJpg = lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg');
    if (!isPng && !isJpg) {
      throw ArgumentError('Format foto header wajib PNG, JPG, atau JPEG.');
    }
    if (bytes.isEmpty) {
      throw ArgumentError('File foto header kosong.');
    }
    if (bytes.length > 15 * 1024 * 1024) {
      throw ArgumentError('Ukuran foto header maksimal 15 MB.');
    }
    final validPngBytes = bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
    final validJpegBytes = bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;
    if ((isPng && !validPngBytes) || (isJpg && !validJpegBytes)) {
      throw ArgumentError('Isi berkas bukan gambar PNG, JPG, atau JPEG yang valid.');
    }
  }

  Future<void> _initPreferences() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();

      final savedKeys = _prefs?.getStringList(_prefKeySubmittedKeys);
      if (savedKeys != null && savedKeys.isNotEmpty) {
        _submittedKeys.addAll(savedKeys);
      }

      final savedSubmissionsJson = _prefs?.getString(_prefKeySubmissions);
      if (savedSubmissionsJson != null && savedSubmissionsJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(savedSubmissionsJson) as List;
          final loaded = decoded
              .map((item) => SubmissionModel.fromJson(item as Map<String, dynamic>))
              .toList();
          if (loaded.isNotEmpty) {
            _submissions
              ..clear()
              ..addAll(loaded);
            _notifySubmissionsChanged();
          }
        } catch (e) {
          debugPrint('Error decoding saved submissions: $e');
        }
      }

      final savedMaterialsJson = _prefs?.getString(_prefKeyMaterials);
      if (savedMaterialsJson != null && savedMaterialsJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(savedMaterialsJson) as Map<String, dynamic>;
          decoded.forEach((code, matList) {
            if (matList is List) {
              final cleanCode = code.trim().toUpperCase();
              final parsed = matList
                  .map((item) => SyllabusModel.fromJson(item as Map<String, dynamic>))
                  .toList();
              _materialsByCourse[cleanCode] = parsed;
              _courseMaterialsByCourse[cleanCode] =
                  parsed.map((m) => _syllabusToCourseMaterial(cleanCode, m)).toList();
            }
          });
          _notifyMaterialsChanged();
        } catch (e) {
          debugPrint('Error decoding saved materials: $e');
        }
      }

      final savedReadNotifs = _prefs?.getStringList(_prefKeyReadNotifications);
      if (savedReadNotifs != null && savedReadNotifs.isNotEmpty) {
        _readNotificationIds.addAll(savedReadNotifs);
      }
      _recomputeUnreadNotificationCount();
    } catch (e) {
      debugPrint('SharedPreferences init fallback: $e');
    }
  }

  void _initSubmissions() {
    if (SupabaseConfig.client == null) {
      _submissions.addAll(SubmissionModel.dummySubmissions);
    }
    _attachSupabaseRealtime();
    _fetchSupabaseMaterials();
  }

  void _attachSupabaseRealtime() {
    final client = SupabaseConfig.client;
    if (client == null || client.auth.currentUser == null) {
      _submissionsSubscription?.cancel();
      _submissionsSubscription = null;
      _materialsSubscription?.cancel();
      _materialsSubscription = null;
      return;
    }

    try {
      _submissionsSubscription?.cancel();
      _submissionsSubscription = client
          .from('submissions')
          .stream(primaryKey: ['id'])
          .listen(
            (data) {
              var hasUncachedNim = false;
              final remoteList = data.map((row) {
                final uid = (row['user_id'] ?? row['student_id'])?.toString().trim() ?? '';
                final cachedProfile = uid.isNotEmpty ? _profileByUserId[uid] : null;
                if (uid.isNotEmpty && cachedProfile == null) {
                  hasUncachedNim = true;
                }
                final enriched = cachedProfile != null
                    ? <String, dynamic>{...row, 'profiles': cachedProfile}
                    : row;
                return SubmissionModel.fromJson(enriched);
              }).toList();
              _submissions
                ..clear()
                ..addAll(remoteList);
              _syncSubmittedKeysFromSubmissions(remoteList);
              _notifySubmissionsChanged();
              _persistSubmissions();
              if (hasUncachedNim) {
                unawaited(_fetchSupabaseSubmissions());
              }
            },
            onError: (err) => debugPrint('Supabase realtime stream error: $err'),
          );
    } catch (e) {
      debugPrint('Supabase stream subscription error: $e');
    }

    try {
      _materialsSubscription?.cancel();
      _materialsSubscription = client
          .from('course_materials')
          .stream(primaryKey: ['id'])
          .listen(
            (data) => _applySupabaseMaterialsRows(data),
            onError: (err) => debugPrint('Supabase materials stream error: $err'),
          );
    } catch (e) {
      debugPrint('Supabase materials subscription error: $e');
    }
  }

  void _notifySubmissionsChanged() {
    if (!_submissionsController.isClosed) {
      _submissionsController.add(List.unmodifiable(_submissions));
    }
    _recomputeUnreadNotificationCount();
  }

  void _notifyMaterialsChanged() {
    if (!_materialsController.isClosed) {
      _materialsController.add(Map.unmodifiable(_materialsByCourse));
    }
    _recomputeUnreadNotificationCount();
  }

  void _notifyEnrollmentsChanged() {
    if (!_enrollmentsController.isClosed) {
      _enrollmentsController.add(List.unmodifiable(_enrollments));
    }
    _recomputeUnreadNotificationCount();
  }

  void _recomputeUnreadNotificationCount() {
    if (_activeScreenNotificationIds != null) {
      int count = 0;
      for (final id in _activeScreenNotificationIds!) {
        if (!_readNotificationIds.contains(id)) count++;
      }
      unreadNotificationCountNotifier.value = count;
      return;
    }

    final ids = <String>{};
    if (SupabaseConfig.client == null) {
      for (final demoId in const ['notif_001', 'notif_002', 'notif_003']) {
        if (!_readNotificationIds.contains(demoId)) ids.add(demoId);
      }
    } else {
      final uid = SupabaseConfig.client?.auth.currentUser?.id;
      final isDosen = AuthService.instance.cachedProfile?.isDosen ?? false;
      for (final s in _submissions) {
        if (isDosen) {
          if (!s.isGraded) {
            final id = 'sub_in_${s.id}';
            if (!_readNotificationIds.contains(id)) ids.add(id);
          }
        } else {
          if (s.isGraded && (uid == null || s.isOwnedBy(uid))) {
            final id = 'grade_${s.id}';
            if (!_readNotificationIds.contains(id)) ids.add(id);
          }
        }
      }
      if (!isDosen) {
        _courseMaterialsByCourse.forEach((_, list) {
          for (final m in list) {
            final id = 'material_${m.id}';
            if (!_readNotificationIds.contains(id)) ids.add(id);
          }
        });
      }
    }
    unreadNotificationCountNotifier.value = ids.length;
  }

  void syncUnreadNotificationIds(Iterable<String> allNotificationIds) {
    _activeScreenNotificationIds = allNotificationIds.toSet();
    _recomputeUnreadNotificationCount();
  }

  Future<void> _persistSubmittedKeys() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.setStringList(_prefKeySubmittedKeys, _submittedKeys.toList());
    } catch (e) {
      debugPrint('Persist submitted keys error: $e');
    }
  }

  Future<void> _persistSubmissions() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(_submissions.map((s) => s.toJson()).toList());
      await _prefs?.setString(_prefKeySubmissions, jsonStr);
    } catch (e) {
      debugPrint('Persist submissions error: $e');
    }
  }

  Future<void> _persistMaterials() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final mapToSave = <String, dynamic>{};
      _materialsByCourse.forEach((code, list) {
        mapToSave[code] = list.map((m) => m.toJson()).toList();
      });
      await _prefs?.setString(_prefKeyMaterials, jsonEncode(mapToSave));
    } catch (e) {
      debugPrint('Persist materials error: $e');
    }
  }

  Future<void> _persistReadNotifications() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.setStringList(_prefKeyReadNotifications, _readNotificationIds.toList());
    } catch (e) {
      debugPrint('Persist read notifications error: $e');
    }
  }

  bool isNotificationRead(String id) => _readNotificationIds.contains(id);

  void markNotificationAsRead(String id) {
    final wasAdded = _readNotificationIds.add(id);
    if (_activeScreenNotificationIds != null) {
      _recomputeUnreadNotificationCount();
    } else if (wasAdded && unreadNotificationCountNotifier.value > 0) {
      unreadNotificationCountNotifier.value = unreadNotificationCountNotifier.value - 1;
    }
    _persistReadNotifications();
  }

  void markAllNotificationsAsRead(List<String> ids) {
    _readNotificationIds.addAll(ids);
    if (_activeScreenNotificationIds != null) {
      _readNotificationIds.addAll(_activeScreenNotificationIds!);
    }
    unreadNotificationCountNotifier.value = 0;
    _persistReadNotifications();
  }

  /// Reset to seed data for testing
  void resetToDefault() {
    _submittedKeys.clear();
    _submissions.clear();
    if (SupabaseConfig.client == null) {
      _submissions.addAll(SubmissionModel.dummySubmissions);
    }
    _materialsByCourse.clear();
    _courseMaterialsByCourse.clear();
    _hasLoadedMaterials = false;
    _loadedMaterialCourseCodes.clear();
    _enrollments.clear();
    _readNotificationIds.clear();
    _activeScreenNotificationIds = null;
    _prefs?.remove(_prefKeySubmittedKeys);
    _prefs?.remove(_prefKeySubmissions);
    _prefs?.remove(_prefKeyMaterials);
    _prefs?.remove(_prefKeyReadNotifications);
    _notifySubmissionsChanged();
    _notifyMaterialsChanged();
    _notifyEnrollmentsChanged();
  }

  void dispose() {
    _submissionsSubscription?.cancel();
    _materialsSubscription?.cancel();
    _submissionsController.close();
    _materialsController.close();
    _enrollmentsController.close();
  }
}
