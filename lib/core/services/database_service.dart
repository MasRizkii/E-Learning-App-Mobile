import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/course_enrollment_model.dart';
import '../models/course_material_model.dart';
import '../models/submission_model.dart';
import '../models/syllabus_model.dart';
import '../models/course_model.dart';
import 'auth_service.dart';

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
  final Map<String, Map<String, dynamic>> _profileByUserId = {};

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

  // In-memory submissions repository
  final List<SubmissionModel> _submissions = [];

  // Broadcast stream controller for realtime submission updates
  late final StreamController<List<SubmissionModel>> _submissionsController =
      StreamController<List<SubmissionModel>>.broadcast();

  Stream<List<SubmissionModel>> get submissionsStream => _submissionsController.stream;
  List<SubmissionModel> get currentSubmissions => List.unmodifiable(_submissions);

  // Dynamic syllabus / materials repository keyed by normalized courseCode
  final Map<String, List<SyllabusModel>> _materialsByCourse = {};
  final Map<String, List<CourseMaterialModel>> _courseMaterialsByCourse = {};

  // Broadcast stream controller for course materials updates
  late final StreamController<Map<String, List<SyllabusModel>>> _materialsController =
      StreamController<Map<String, List<SyllabusModel>>>.broadcast();

  Stream<Map<String, List<SyllabusModel>>> get materialsStream => _materialsController.stream;

  // Student course enrollments
  final List<CourseEnrollmentModel> _enrollments = [];
  late final StreamController<List<CourseEnrollmentModel>> _enrollmentsController =
      StreamController<List<CourseEnrollmentModel>>.broadcast();

  Stream<List<CourseEnrollmentModel>> get enrollmentsStream => _enrollmentsController.stream;
  List<CourseEnrollmentModel> get currentEnrollments => List.unmodifiable(_enrollments);

  Future<void> refreshMaterials() => _fetchSupabaseMaterials();

  // Set of keys for tracking submitted assignments persistently
  final Set<String> _submittedKeys = {};

  // Set of read notification IDs & reactive unread counter
  final Set<String> _readNotificationIds = {};
  Set<String>? _activeScreenNotificationIds;
  final ValueNotifier<int> unreadNotificationCountNotifier = ValueNotifier<int>(3);

  Future<void> _initPreferences() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();

      // 1. Load submitted assignment keys
      final savedKeys = _prefs?.getStringList(_prefKeySubmittedKeys);
      if (savedKeys != null && savedKeys.isNotEmpty) {
        _submittedKeys.addAll(savedKeys);
      }

      // 2. Load submissions
      final savedSubmissionsJson = _prefs?.getString(_prefKeySubmissions);
      if (savedSubmissionsJson != null && savedSubmissionsJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(savedSubmissionsJson) as List;
          final loaded = decoded.map((item) => SubmissionModel.fromJson(item as Map<String, dynamic>)).toList();
          if (loaded.isNotEmpty) {
            _submissions.clear();
            _submissions.addAll(loaded);
            _notifySubmissionsChanged();
          }
        } catch (e) {
          debugPrint('Error decoding saved submissions: $e');
        }
      }

      // 3. Load dynamic course materials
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
              _courseMaterialsByCourse[cleanCode] = parsed
                  .map(
                    (m) => CourseMaterialModel(
                      id: '${cleanCode}_week_${m.weekNumber}',
                      courseId: cleanCode,
                      weekNumber: m.weekNumber,
                      title: m.title,
                      date: m.date,
                      description: m.description,
                      hasAssignment: m.hasAssignment,
                      deadline: m.deadline,
                      status: m.status,
                      attachmentName: m.attachmentName,
                      attachmentSize: m.attachmentSize,
                      attachmentUrl: m.attachmentUrl,
                      assignmentTitle: m.assignmentTitle,
                      assignmentDescription: m.assignmentDescription,
                      assignmentFileName: m.assignmentFileName,
                      assignmentFileSize: m.assignmentFileSize,
                      assignmentFileUrl: m.assignmentFileUrl,
                    ),
                  )
                  .toList();
            }
          });
          _notifyMaterialsChanged();
        } catch (e) {
          debugPrint('Error decoding saved materials: $e');
        }
      }

      // 4. Load read notification IDs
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
    // Listen to Supabase Realtime if client is available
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
            onError: (err) {
              debugPrint('Supabase realtime stream error: $err');
            },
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
            (data) {
              _applySupabaseMaterialsRows(data);
            },
            onError: (err) {
              debugPrint('Supabase materials stream error: $err');
            },
          );
    } catch (e) {
      debugPrint('Supabase materials subscription error: $e');
    }
  }

  /// Fetch immediately after sign-in. Realtime is only a live update channel;
  /// it must not be the sole way a lecturer discovers prior submissions.
  Future<void> _fetchSupabaseSubmissions() async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    try {
      final response = await client.from('submissions').select().order('created_at', ascending: false);
      final userIds = response
          .map((row) => (row['user_id'] ?? row['student_id'])?.toString().trim() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();
      if (userIds.isNotEmpty) {
        try {
          final profiles = await client
              .from('profiles')
              .select('id, nim, nama_lengkap, avatar_url')
              .inFilter('id', userIds);
          for (final p in profiles) {
            final pid = p['id']?.toString().trim() ?? '';
            if (pid.isNotEmpty) {
              _profileByUserId[pid] = Map<String, dynamic>.from(p);
            }
          }
        } catch (e) {
          debugPrint('Profiles enrichment skipped: $e');
        }
      }

      final remoteList = response.map((row) {
        final uid = (row['user_id'] ?? row['student_id'])?.toString().trim() ?? '';
        final profile = uid.isNotEmpty ? _profileByUserId[uid] : null;
        final enriched = profile != null ? <String, dynamic>{...row, 'profiles': profile} : row;
        return SubmissionModel.fromJson(enriched);
      }).toList();
      _submissions
        ..clear()
        ..addAll(remoteList);
      _syncSubmittedKeysFromSubmissions(remoteList);
      _notifySubmissionsChanged();
      await _persistSubmissions();
    } catch (e) {
      debugPrint('Supabase submissions fetch fallback: $e');
    }
  }

  void _applySupabaseMaterialsRows(List<Map<String, dynamic>> rows) {
    _materialsByCourse.clear();
    _courseMaterialsByCourse.clear();
    for (final row in rows) {
      final mat = CourseMaterialModel.fromJson(row);
      final courseCode = mat.courseId.trim().toUpperCase();
      if (courseCode.isEmpty) continue;

      final matList = _courseMaterialsByCourse.putIfAbsent(courseCode, () => []);
      final matIdx = matList.indexWhere((m) => m.weekNumber == mat.weekNumber);
      if (matIdx >= 0) {
        matList[matIdx] = mat;
      } else {
        matList.add(mat);
        matList.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
      }

      final syllabus = mat.toSyllabusModel();
      final currentList = _materialsByCourse.putIfAbsent(courseCode, () => []);
      final idx = currentList.indexWhere((s) => s.weekNumber == syllabus.weekNumber);
      if (idx >= 0) {
        currentList[idx] = syllabus;
      } else {
        currentList.add(syllabus);
        currentList.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
      }
    }
    _notifyMaterialsChanged();
    _persistMaterials();
  }

  Future<void> _fetchSupabaseMaterials() async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    try {
      final response = await client.from('course_materials').select().order('week_number');
      _applySupabaseMaterialsRows(List<Map<String, dynamic>>.from(response));
    } catch (e) {
      debugPrint('Supabase materials fetch fallback: $e');
    }
  }

  Future<List<CourseEnrollmentModel>> fetchMyEnrollments({bool notify = true}) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      return List.unmodifiable(_enrollments);
    }

    final inFlight = _inFlightEnrollmentsFetch;
    if (inFlight != null) {
      return await inFlight;
    }

    final future = () async {
      final prevSig = _enrollments.map((e) => '${e.id}:${e.courseCode}').join('|');
      try {
        final rows = await client
            .from('course_enrollments')
            .select()
            .eq('student_id', user.id)
            .order('enrolled_at', ascending: false);
        _enrollments
          ..clear()
          ..addAll(rows.map((r) => CourseEnrollmentModel.fromJson(r)));
        final newSig = _enrollments.map((e) => '${e.id}:${e.courseCode}').join('|');
        if (notify && newSig != prevSig) {
          _notifyEnrollmentsChanged();
        }
      } catch (e) {
        debugPrint('Supabase enrollments fetch error: $e');
      }
      return List<CourseEnrollmentModel>.unmodifiable(_enrollments);
    }();

    _inFlightEnrollmentsFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightEnrollmentsFetch, future)) {
        _inFlightEnrollmentsFetch = null;
      }
    }
  }

  bool isEnrolledInCourse(String courseCode) {
    final cleanCode = courseCode.trim().toUpperCase();
    return _enrollments.any(
      (e) => e.courseCode.trim().toUpperCase() == cleanCode || e.courseId.trim().toUpperCase() == cleanCode,
    );
  }

  Future<CourseEnrollmentModel> enrollInCourse({
    required String courseCode,
    String? enrollmentKey,
  }) async {
    final cleanCode = courseCode.trim().toUpperCase();
    final client = SupabaseConfig.client;
    if (client == null) {
      final existingIdx = _enrollments.indexWhere(
        (e) => e.courseCode.toUpperCase() == cleanCode || e.courseId.toUpperCase() == cleanCode,
      );
      if (existingIdx >= 0) return _enrollments[existingIdx];
      final local = CourseEnrollmentModel(
        id: 'local_enroll_${cleanCode}_${DateTime.now().millisecondsSinceEpoch}',
        courseId: cleanCode,
        courseCode: cleanCode,
        studentId: 'local_student',
        enrolledAt: DateTime.now(),
      );
      _enrollments.insert(0, local);
      _notifyEnrollmentsChanged();
      return local;
    }

    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Anda harus masuk sebelum mendaftar mata kuliah.');
    }

    final CourseEnrollmentModel enrollment;
    try {
      final result = await client.rpc(
        'enroll_in_course',
        params: {
          'p_course_code': cleanCode,
          'p_enrollment_key': enrollmentKey?.trim(),
        },
      );

      Map<String, dynamic> row;
      if (result is List && result.isNotEmpty) {
        row = Map<String, dynamic>.from(result.first as Map);
      } else if (result is Map) {
        row = Map<String, dynamic>.from(result);
      } else {
        throw StateError('Pendaftaran mata kuliah tidak mengembalikan data.');
      }
      enrollment = CourseEnrollmentModel.fromJson(row);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202' ||
          e.message.contains('Could not find the function public.enroll_in_course')) {
        throw StateError(
          'Fungsi database enroll_in_course belum diterapkan di Supabase. Jalankan migrasi SQL terbaru pada Supabase SQL Editor lalu muat ulang.',
        );
      }
      rethrow;
    }

    final idx = _enrollments.indexWhere(
      (e) => e.id == enrollment.id || e.courseCode == enrollment.courseCode,
    );
    if (idx >= 0) {
      _enrollments[idx] = enrollment;
    } else {
      _enrollments.insert(0, enrollment);
    }
    _notifyEnrollmentsChanged();
    return enrollment;
  }

  List<CourseModel> _filterEnrolledCourses(
    List<CourseModel> allCourses,
    List<CourseEnrollmentModel> enrollments,
  ) {
    final enrolledCodes = enrollments
        .expand((e) => [e.courseCode.trim().toUpperCase(), e.courseId.trim().toUpperCase()])
        .where((s) => s.isNotEmpty)
        .toSet();
    return allCourses
        .where((c) =>
            enrolledCodes.contains(c.courseCode.trim().toUpperCase()) ||
            enrolledCodes.contains(c.id.trim().toUpperCase()))
        .toList();
  }

  /// Resolves enrolled [CourseModel] items using preloaded [enrollments]
  /// (without re-fetching/re-emitting enrollments, avoiding stream feedback loops).
  Future<List<CourseModel>> resolveEnrolledCourses(
    List<CourseEnrollmentModel> enrollments,
  ) async {
    final client = SupabaseConfig.client;
    if (client == null) {
      if (enrollments.isEmpty) return CourseModel.dummyList;
      final enrolledCodes = enrollments.map((e) => e.courseCode.toUpperCase()).toSet();
      return CourseModel.dummyList
          .where((c) => enrolledCodes.contains(c.courseCode.toUpperCase()))
          .toList();
    }

    final allCourses = await fetchCourses();
    return _filterEnrolledCourses(allCourses, enrollments);
  }

  Future<List<CourseModel>> fetchMyEnrolledCourses() async {
    final client = SupabaseConfig.client;
    if (client == null) {
      return resolveEnrolledCourses(_enrollments);
    }

    final results = await Future.wait([
      fetchCourses(),
      fetchMyEnrollments(notify: false),
    ]);
    return _filterEnrolledCourses(
      results[0] as List<CourseModel>,
      results[1] as List<CourseEnrollmentModel>,
    );
  }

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

  Future<({Uint8List bytes, String ext, String mime})> _shrinkHeaderIfSmaller(
    Uint8List fileBytes,
    String ext,
    String mime,
  ) async {
    // Only attempt resize for larger images (> 600 KB) to avoid unnecessary re-encoding.
    if (fileBytes.length <= 600 * 1024) {
      return (bytes: fileBytes, ext: ext, mime: mime);
    }
    try {
      final codec = await ui.instantiateImageCodec(fileBytes, targetWidth: 1200);
      final frame = await codec.getNextFrame();
      try {
        final byteData = await frame.image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final resized = byteData.buffer.asUint8List();
          if (resized.isNotEmpty && resized.length < fileBytes.length) {
            return (bytes: resized, ext: 'png', mime: 'image/png');
          }
        }
      } finally {
        frame.image.dispose();
        codec.dispose();
      }
    } catch (_) {}
    return (bytes: fileBytes, ext: ext, mime: mime);
  }

  Future<String> uploadCourseHeaderImage({
    required String courseCode,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    validateCourseHeaderFile(fileBytes, fileName);
    final lowerName = fileName.trim().toLowerCase();
    final isPng = lowerName.endsWith('.png');
    final initialExt = isPng ? 'png' : (lowerName.endsWith('.jpeg') ? 'jpeg' : 'jpg');
    final initialMime = isPng ? 'image/png' : 'image/jpeg';

    final optimized = await _shrinkHeaderIfSmaller(fileBytes, initialExt, initialMime);
    final uploadBytes = optimized.bytes;
    final ext = optimized.ext;
    final mime = optimized.mime;

    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      return 'data:$mime;base64,${base64Encode(uploadBytes)}';
    }

    final cleanCode = courseCode.trim().isEmpty
        ? 'COURSE'
        : courseCode.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9_-]'), '_');
    final path = '${user.id}/${cleanCode}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    try {
      await client.storage.from('course-headers').uploadBinary(
            path,
            uploadBytes,
            fileOptions: FileOptions(contentType: mime, upsert: true),
          );
      return client.storage.from('course-headers').getPublicUrl(path);
    } on StorageException catch (e) {
      if (e.message.toLowerCase().contains('bucket') || e.statusCode == '404') {
        return 'data:$mime;base64,${base64Encode(uploadBytes)}';
      }
      rethrow;
    }
  }

  Future<String> uploadCourseMaterialFile({
    required String courseCode,
    required int weekNumber,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    if (fileBytes.isEmpty) {
      throw ArgumentError('Berkas yang dipilih kosong.');
    }
    if (fileBytes.length > 15 * 1024 * 1024) {
      throw ArgumentError('Ukuran berkas melebihi batas maksimal 15 MB.');
    }

    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      return 'local:$fileName';
    }

    final cleanCode = courseCode.trim().isEmpty
        ? 'COURSE'
        : courseCode.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9_-]'), '_');
    final safeName = fileName.trim().replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '${user.id}/${cleanCode}_week_${weekNumber}_${DateTime.now().millisecondsSinceEpoch}_$safeName';

    try {
      await client.storage.from('course-materials').uploadBinary(
            path,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );
      return client.storage.from('course-materials').getPublicUrl(path);
    } on StorageException catch (_) {
      return 'local:$fileName';
    }
  }

  Future<List<EnrolledStudentModel>> fetchCourseStudents(String courseCode) async {
    final cleanCode = courseCode.trim().toUpperCase();
    final client = SupabaseConfig.client;
    if (client == null) {
      return [
        EnrolledStudentModel(
          enrollmentId: 'demo_1',
          studentId: 'stu_001',
          courseCode: cleanCode,
          namaLengkap: 'Arya Pratama',
          nim: 'TIK2023001',
          email: 'arya.pratama@unwahas.ac.id',
          programStudi: 'Teknik Informatika',
          semester: 5,
          enrolledAt: DateTime(2026, 9, 1, 8, 30),
          submittedCount: getSubmissions(courseCode: cleanCode).length,
        ),
        EnrolledStudentModel(
          enrollmentId: 'demo_2',
          studentId: 'stu_002',
          courseCode: cleanCode,
          namaLengkap: 'Nadia Putri Maharani',
          nim: 'TIK2023014',
          email: 'nadia.putri@unwahas.ac.id',
          programStudi: 'Teknik Informatika',
          semester: 5,
          enrolledAt: DateTime(2026, 9, 2, 10, 15),
          submittedCount: 1,
        ),
      ];
    }

    try {
      final rpcRows = await client.rpc(
        'get_course_students',
        params: {'p_course_code': cleanCode},
      );
      if (rpcRows is List) {
        return rpcRows
            .map((r) => EnrolledStudentModel.fromJson(Map<String, dynamic>.from(r as Map)))
            .toList();
      }
    } catch (e) {
      debugPrint('RPC get_course_students fallback: $e');
    }

    try {
      final rows = await client
          .from('course_enrollments')
          .select('*, profiles:student_id(nama_lengkap, nim, email, program_studi, semester, avatar_url)')
          .eq('course_code', cleanCode)
          .order('enrolled_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows)
          .map(EnrolledStudentModel.fromJson)
          .toList();
    } catch (e) {
      debugPrint('Direct course_enrollments query fallback: $e');
      return const [];
    }
  }

  Future<String> _resolveCurrentLecturerName(
    SupabaseClient client,
    User user,
    String? explicitName,
  ) async {
    if (explicitName != null && explicitName.trim().isNotEmpty) {
      return explicitName.trim();
    }
    final metaName = (user.userMetadata?['nama_lengkap'] as String?)?.trim() ?? '';
    if (metaName.isNotEmpty) return metaName;
    try {
      final profileRow = await client
          .from('profiles')
          .select('nama_lengkap')
          .eq('id', user.id)
          .maybeSingle();
      final dbName = (profileRow?['nama_lengkap'] as String?)?.trim() ?? '';
      if (dbName.isNotEmpty) return dbName;
    } catch (_) {}
    return 'Dosen Pengampu';
  }

  Future<List<CourseModel>> fetchCourses({bool onlyCurrentLecturer = false}) async {
    final client = SupabaseConfig.client;
    if (client == null) return CourseModel.dummyList;

    if (!onlyCurrentLecturer && _inFlightCoursesFetch != null) {
      return await _inFlightCoursesFetch!;
    }

    final future = () async {
      List<dynamic> rows;
      try {
        var query = client
            .from('courses')
            .select('*, profiles:lecturer_id(nama_lengkap, avatar_url)')
            .eq('is_active', true);
        if (onlyCurrentLecturer) {
          final user = client.auth.currentUser;
          if (user == null) return const <CourseModel>[];
          query = query.eq('lecturer_id', user.id);
        }
        rows = await query.order('created_at', ascending: false);
      } catch (_) {
        var fallbackQuery = client.from('courses').select().eq('is_active', true);
        if (onlyCurrentLecturer) {
          final user = client.auth.currentUser;
          if (user == null) return const <CourseModel>[];
          fallbackQuery = fallbackQuery.eq('lecturer_id', user.id);
        }
        rows = await fallbackQuery.order('created_at', ascending: false);
      }

      if (rows.isEmpty) return const <CourseModel>[];

      final currentUser = client.auth.currentUser;
      String? ownName;
      final mapped = <CourseModel>[];
      for (final raw in rows) {
        final map = Map<String, dynamic>.from(raw as Map);
        _applyJoinedLecturerProfile(map);
        var course = CourseModel.fromJson(map);
        if (course.lecturer == 'Dosen Pengampu' &&
            currentUser != null &&
            course.dosenId == currentUser.id) {
          ownName ??= await _resolveCurrentLecturerName(client, currentUser, null);
          if (ownName.isNotEmpty && ownName != 'Dosen Pengampu') {
            course = course.copyWith(lecturer: ownName);
          }
        }
        mapped.add(course);
      }
      return mapped;
    }();

    if (onlyCurrentLecturer) {
      return await future;
    }

    _inFlightCoursesFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightCoursesFetch, future)) {
        _inFlightCoursesFetch = null;
      }
    }
  }

  Future<CourseModel> createCourse({
    required String code,
    required String title,
    required int sks,
    required String imageUrl,
    required String description,
    required String programStudi,
    required String scheduleDay,
    required String scheduleTime,
    required String room,
    required bool requiresEnrollment,
    String? enrollmentKey,
    String? lecturerName,
  }) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) throw StateError('Anda harus masuk sebagai dosen.');
    final cleanCode = code.trim().toUpperCase();
    final existing = await client
        .from('courses')
        .select('id, kode_mk, nama_mk')
        .ilike('kode_mk', cleanCode)
        .maybeSingle();
    if (existing != null) {
      throw StateError(
        'Kode mata kuliah "$cleanCode" sudah digunakan oleh mata kuliah "${existing['nama_mk'] ?? cleanCode}". Gunakan kode mata kuliah lain.',
      );
    }

    final keyText = enrollmentKey?.trim() ?? '';
    final hasKey = requiresEnrollment || keyText.isNotEmpty;
    final resolvedLecturer = await _resolveCurrentLecturerName(client, user, lecturerName);
    final lecturerAvatar = AuthService.instance.cachedProfile?.avatarUrl;

    final basePayload = <String, dynamic>{
      'kode_mk': cleanCode,
      'nama_mk': title.trim(),
      'sks': sks,
      'semester': 1,
      'lecturer_id': user.id,
      'image_url': imageUrl,
      'description': description,
      'program_studi': programStudi,
      'jadwal_hari': scheduleDay,
      'jadwal_jam': scheduleTime,
      'ruang': room,
      'enrollment_required': hasKey,
    };

    Map<String, dynamic> row;
    try {
      row = await client
          .from('courses')
          .insert({
            ...basePayload,
            'lecturer_name': resolvedLecturer,
            if (lecturerAvatar != null && lecturerAvatar.isNotEmpty)
              'lecturer_avatar_url': lecturerAvatar,
          })
          .select('*, profiles:lecturer_id(nama_lengkap, avatar_url)')
          .single();
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw StateError(
          'Kode mata kuliah "$cleanCode" sudah digunakan. Gunakan kode mata kuliah yang berbeda.',
        );
      }
      if (e.message.contains('lecturer_name') || e.message.contains('lecturer_avatar_url')) {
        row = await client.from('courses').insert(basePayload).select().single();
      } else {
        rethrow;
      }
    }

    if (hasKey && keyText.isNotEmpty) {
      try {
        await client.rpc('set_course_enrollment_key', params: {
          'p_course_code': cleanCode,
          'p_enrollment_key': keyText,
        });
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST202') {
          throw StateError(
            'Kursus tersimpan, tetapi kunci pendaftaran membutuhkan fungsi RPC set_course_enrollment_key (jalankan migrasi SQL Supabase terlebih dahulu).',
          );
        }
        rethrow;
      }
    }

    final created = CourseModel.fromJson(row);
    return created.lecturer == 'Dosen Pengampu'
        ? created.copyWith(lecturer: resolvedLecturer)
        : created;
  }

  void _applyJoinedLecturerProfile(Map<String, dynamic> row) {
    final profile = row['profiles'];
    if (profile is! Map) return;
    final profileName = profile['nama_lengkap']?.toString().trim() ?? '';
    if (profileName.isNotEmpty) {
      row['lecturer_name'] = profileName;
    }
    if (profile.containsKey('avatar_url')) {
      row['lecturer_avatar_url'] = profile['avatar_url'];
    }
  }

  /// Fetches the freshest course metadata (including joined lecturer avatar) directly from Supabase.
  Future<CourseModel?> fetchCourseByCode(String courseCode) async {
    final client = SupabaseConfig.client;
    if (client == null) return null;
    final cleanCode = courseCode.trim().toUpperCase();
    if (cleanCode.isEmpty) return null;

    try {
      final raw = await client
          .from('courses')
          .select('*, profiles:lecturer_id(nama_lengkap, avatar_url)')
          .ilike('kode_mk', cleanCode)
          .maybeSingle();
      if (raw == null) return null;
      final map = Map<String, dynamic>.from(raw);
      _applyJoinedLecturerProfile(map);
      return CourseModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateCourseDetails({
    required String courseCode,
    required String title,
    required String description,
    required String imageUrl,
    required String day,
    required String time,
    required String room,
    String? lecturerName,
    String? enrollmentKey,
    bool updateEnrollmentKey = false,
  }) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) throw StateError('Sesi dosen tidak ditemukan.');
    final payload = <String, dynamic>{
      'nama_mk': title.trim(),
      'description': description.trim(),
      'image_url': imageUrl.trim(),
      'jadwal_hari': day,
      'jadwal_jam': time.trim(),
      'ruang': room.trim(),
      if (lecturerName != null && lecturerName.trim().isNotEmpty)
        'lecturer_name': lecturerName.trim(),
    };
    try {
      await client
          .from('courses')
          .update(payload)
          .eq('kode_mk', courseCode)
          .eq('lecturer_id', user.id)
          .select()
          .single();
    } on PostgrestException catch (e) {
      if (e.message.contains('lecturer_name')) {
        payload.remove('lecturer_name');
        await client
            .from('courses')
            .update(payload)
            .eq('kode_mk', courseCode)
            .eq('lecturer_id', user.id)
            .select()
            .single();
      } else {
        rethrow;
      }
    }

    if (updateEnrollmentKey) {
      await client.rpc('set_course_enrollment_key', params: {
        'p_course_code': courseCode.trim().toUpperCase(),
        'p_enrollment_key': enrollmentKey?.trim() ?? '',
      });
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
        if (!_readNotificationIds.contains(id)) {
          count++;
        }
      }
      unreadNotificationCountNotifier.value = count;
      return;
    }

    final ids = <String>{};
    if (SupabaseConfig.client == null) {
      for (final demoId in const ['notif_001', 'notif_002', 'notif_003']) {
        if (!_readNotificationIds.contains(demoId)) {
          ids.add(demoId);
        }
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
        _courseMaterialsByCourse.forEach((courseCode, list) {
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

  String _buildKey(String courseCode, String? topicTitle, String? weekLabel) {
    final cleanCourse = courseCode.trim().toUpperCase();
    final cleanTopic = (topicTitle ?? '').trim().toLowerCase();
    final cleanWeek = (weekLabel ?? '').trim().toLowerCase();
    return '$cleanCourse|$cleanTopic|$cleanWeek';
  }

  String _normalizeMaterialKey(String materialId) =>
      'mat:${materialId.trim().toUpperCase()}';

  int? _extractWeekNumber(String? text) {
    if (text == null || text.isEmpty) return null;
    final match = RegExp(r'Minggu\s+(\d+)', caseSensitive: false).firstMatch(text);
    return match != null ? int.tryParse(match.group(1) ?? '') : null;
  }

  String _extractTopicFromWeekLabel(String? weekLabel) {
    if (weekLabel == null || weekLabel.isEmpty) return '';
    final idx = weekLabel.indexOf('•');
    if (idx < 0) return weekLabel.trim();
    return weekLabel.substring(idx + 1).trim();
  }

  void _addSubmittedKeys({
    required String courseCode,
    String? topicTitle,
    String? weekLabel,
    String? materialId,
  }) {
    final cleanCourse = courseCode.trim().toUpperCase();
    _submittedKeys.add(_buildKey(cleanCourse, topicTitle, weekLabel));
    if (topicTitle != null && topicTitle.trim().isNotEmpty) {
      _submittedKeys.add(_buildKey(cleanCourse, topicTitle, ''));
    }
    if (weekLabel != null && weekLabel.trim().isNotEmpty) {
      final extractedTopic = _extractTopicFromWeekLabel(weekLabel);
      if (extractedTopic.isNotEmpty) {
        _submittedKeys.add(_buildKey(cleanCourse, extractedTopic, ''));
        _submittedKeys.add(_buildKey(cleanCourse, extractedTopic, weekLabel));
      }
      final weekNum = _extractWeekNumber(weekLabel);
      if (weekNum != null) {
        _submittedKeys.add(_normalizeMaterialKey('${cleanCourse}_week_$weekNum'));
      }
    }
    if (materialId != null && materialId.trim().isNotEmpty) {
      _submittedKeys.add(_normalizeMaterialKey(materialId));
    }
    if (topicTitle == null && weekLabel == null && materialId == null) {
      _submittedKeys.add(cleanCourse);
    }
  }

  static const Set<String> _seedSubmissionIds = {'sub_001', 'sub_002', 'sub_003'};

  bool _isSubmissionOwnedByCurrentStudent(SubmissionModel s, String? uid) {
    if (uid != null) return s.isOwnedBy(uid);
    return !_seedSubmissionIds.contains(s.id);
  }

  void _syncSubmittedKeysFromSubmissions(List<SubmissionModel> list) {
    final uid = SupabaseConfig.client?.auth.currentUser?.id;
    var changed = false;
    for (final s in list) {
      if (!_isSubmissionOwnedByCurrentStudent(s, uid)) continue;
      final beforeCount = _submittedKeys.length;
      final topic = _extractTopicFromWeekLabel(s.weekLabel);
      _addSubmittedKeys(
        courseCode: s.courseCode,
        topicTitle: topic.isNotEmpty ? topic : s.weekLabel,
        weekLabel: s.weekLabel,
        materialId: s.materialId,
      );
      if (_submittedKeys.length != beforeCount) changed = true;
    }
    if (changed) {
      _persistSubmittedKeys();
    }
  }

  /// Mark an assignment as submitted persistently
  void markAssignmentSubmitted({
    required String courseCode,
    String? topicTitle,
    String? weekLabel,
    String? materialId,
  }) {
    _addSubmittedKeys(
      courseCode: courseCode,
      topicTitle: topicTitle,
      weekLabel: weekLabel,
      materialId: materialId,
    );
    _persistSubmittedKeys();
    _notifySubmissionsChanged();
  }

  /// Check if an assignment is already submitted
  bool isAssignmentSubmitted({
    required String courseCode,
    String? topicTitle,
    String? weekLabel,
    String? materialId,
  }) {
    final cleanCourse = courseCode.trim().toUpperCase();
    final key = _buildKey(cleanCourse, topicTitle, weekLabel);
    if (_submittedKeys.contains(key)) return true;
    if (materialId != null &&
        materialId.trim().isNotEmpty &&
        _submittedKeys.contains(_normalizeMaterialKey(materialId))) {
      return true;
    }
    final weekNum = _extractWeekNumber(weekLabel);
    if (weekNum != null &&
        _submittedKeys.contains(_normalizeMaterialKey('${cleanCourse}_week_$weekNum'))) {
      return true;
    }
    if (topicTitle != null &&
        topicTitle.trim().isNotEmpty &&
        _submittedKeys.contains(_buildKey(cleanCourse, topicTitle, ''))) {
      return true;
    }
    if (topicTitle == null && weekLabel == null && materialId == null) {
      if (_submittedKeys.contains(cleanCourse)) return true;
    }

    final uid = SupabaseConfig.client?.auth.currentUser?.id;
    for (final s in _submissions) {
      if (!_isSubmissionOwnedByCurrentStudent(s, uid)) continue;
      if (s.courseCode.trim().toUpperCase() != cleanCourse) continue;
      if (materialId != null &&
          materialId.trim().isNotEmpty &&
          s.materialId.trim().toUpperCase() == materialId.trim().toUpperCase()) {
        return true;
      }
      if (weekNum != null && _extractWeekNumber(s.weekLabel) == weekNum) {
        return true;
      }
      if (topicTitle != null &&
          topicTitle.trim().isNotEmpty &&
          s.weekLabel.toLowerCase().contains(topicTitle.trim().toLowerCase())) {
        return true;
      }
    }
    return false;
  }

  /// Get the existing submission model for course & topic
  SubmissionModel? getSubmissionFor({
    required String courseCode,
    String? topicTitle,
    String? materialId,
    int? weekNumber,
  }) {
    final cleanCourse = courseCode.trim().toUpperCase();
    final uid = SupabaseConfig.client?.auth.currentUser?.id;
    final matches = _submissions.where((s) {
      if (!_isSubmissionOwnedByCurrentStudent(s, uid)) return false;
      final matchCourse = s.courseCode.trim().toUpperCase() == cleanCourse;
      if (!matchCourse) return false;
      if (materialId != null &&
          materialId.trim().isNotEmpty &&
          s.materialId.trim().toUpperCase() == materialId.trim().toUpperCase()) {
        return true;
      }
      if (weekNumber != null && _extractWeekNumber(s.weekLabel) == weekNumber) {
        return true;
      }
      if (topicTitle != null && topicTitle.isNotEmpty) {
        return s.weekLabel.toLowerCase().contains(topicTitle.toLowerCase());
      }
      return true;
    });
    return matches.isNotEmpty ? matches.first : null;
  }

  /// Get submissions filtered by course code or material ID
  List<SubmissionModel> getSubmissions({String? courseCode, String? materialId}) {
    return _submissions.where((s) {
      if (courseCode != null &&
          s.courseCode.trim().toUpperCase() != courseCode.trim().toUpperCase()) {
        return false;
      }
      if (materialId != null && s.materialId != materialId) return false;
      return true;
    }).toList();
  }

  /// Get pending (ungraded) submissions count
  int getPendingCount({String? courseCode}) {
    return _submissions.where((s) {
      if (courseCode != null &&
          s.courseCode.trim().toUpperCase() != courseCode.trim().toUpperCase()) {
        return false;
      }
      return !s.isGraded;
    }).length;
  }

  /// Submit an assignment (called by student)
  Future<void> submitAssignment(
    SubmissionModel submission, {
    Uint8List? fileBytes,
  }) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client != null && user == null) {
      throw StateError('Anda harus masuk sebelum mengumpulkan tugas.');
    }

    SubmissionModel toPersist = submission;
    if (client != null) {
      if (fileBytes == null) {
        throw StateError('Data berkas tidak terbaca. Pilih ulang file tugas Anda.');
      }
      final safeName = submission.fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final cleanCourse = submission.courseCode.trim().toUpperCase();
      final storagePath = '${user!.id}/$cleanCourse/${submission.id}_$safeName';
      await client.storage.from('assignment-submissions').uploadBinary(
            storagePath,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );
      final currentProfile = AuthService.instance.cachedProfile ?? await AuthService.instance.currentProfile();
      toPersist = submission.copyWith(
        userId: user.id,
        studentName: submission.studentName.trim().isNotEmpty && submission.studentName != 'Mahasiswa UNWAHAS'
            ? submission.studentName
            : (currentProfile?.namaLengkap.isNotEmpty == true ? currentProfile!.namaLengkap : submission.studentName),
        studentNim: submission.studentNim.trim().isNotEmpty
            ? submission.studentNim
            : (currentProfile?.identifierId ?? ''),
        studentAvatar: submission.studentAvatar ?? currentProfile?.avatarUrl,
        fileUrl: 'storage:assignment-submissions:$storagePath',
      );

      final payload = toPersist.toJson()
        ..['user_id'] = user.id
        ..remove('grade')
        ..remove('feedback')
        ..remove('graded_at');
      await client.from('submissions').insert(payload);
    }

    // Mark as submitted in persistent tracker
    final topic = _extractTopicFromWeekLabel(toPersist.weekLabel);
    markAssignmentSubmitted(
      courseCode: toPersist.courseCode,
      topicTitle: topic.isNotEmpty ? topic : toPersist.weekLabel,
      weekLabel: toPersist.weekLabel,
      materialId: toPersist.materialId,
    );

    // Add or replace in local state
    final existingIdx = _submissions.indexWhere((s) => s.id == toPersist.id);
    if (existingIdx >= 0) {
      _submissions[existingIdx] = toPersist;
    } else {
      _submissions.insert(0, toPersist);
    }
    _persistSubmissions();
    _notifySubmissionsChanged();

    await _fetchSupabaseSubmissions();
  }

  Future<String?> getSignedSubmissionUrl(String fileUrl) async {
    final trimmed = fileUrl.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('storage:')) {
      final client = SupabaseConfig.client;
      if (client == null) return null;
      final rest = trimmed.substring('storage:'.length);
      final sep = rest.indexOf(':');
      if (sep <= 0 || sep >= rest.length - 1) return null;
      final bucket = rest.substring(0, sep);
      final path = rest.substring(sep + 1);
      return client.storage.from(bucket).createSignedUrl(path, 3600);
    }
    if (trimmed.startsWith('https://storage.googleapis.com/elearning-unwahas/')) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return null;
  }

  /// Grade a submission (called by lecturer). Propagates Supabase/RLS errors instead
  /// of optimistically reporting success locally.
  Future<void> gradeSubmission({
    required String submissionId,
    required double grade,
    required String feedback,
  }) async {
    final client = SupabaseConfig.client;
    final now = DateTime.now();
    if (client != null) {
      if (client.auth.currentUser == null) {
        throw StateError('Anda harus masuk sebelum memberi nilai.');
      }
      await client
          .from('submissions')
          .update({
            'grade': grade,
            'feedback': feedback,
            'graded_at': now.toIso8601String(),
          })
          .eq('id', submissionId)
          .select()
          .single();
    }

    final idx = _submissions.indexWhere((s) => s.id == submissionId);
    if (idx >= 0) {
      final updated = _submissions[idx].copyWith(
        grade: grade,
        feedback: feedback,
        gradedAt: now,
      );
      _submissions[idx] = updated;
      await _persistSubmissions();
      _notifySubmissionsChanged();
    }
  }

  /// Get distinct syllabus & materials for a specific course
  List<SyllabusModel> getSyllabusForCourse(String courseCode) {
    final cleanCode = courseCode.trim().toUpperCase();
    if (_materialsByCourse.containsKey(cleanCode) && _materialsByCourse[cleanCode]!.isNotEmpty) {
      return List.unmodifiable(_materialsByCourse[cleanCode]!);
    }

    if (SupabaseConfig.client != null) return const [];

    // Default to the tailored course syllabus from SyllabusModel in offline demo/test mode
    final tailored = SyllabusModel.getSyllabusForCourse(courseCode);
    _materialsByCourse[cleanCode] = List.from(tailored);
    return List.unmodifiable(_materialsByCourse[cleanCode]!);
  }

  CourseMaterialModel? getCourseMaterial(String courseCode, int weekNumber) {
    final cleanCode = courseCode.trim().toUpperCase();
    final list = _courseMaterialsByCourse[cleanCode];
    if (list != null) {
      for (final item in list) {
        if (item.weekNumber == weekNumber) return item;
      }
    }
    final sylList = _materialsByCourse[cleanCode];
    if (sylList != null) {
      for (final m in sylList) {
        if (m.weekNumber == weekNumber) {
          return CourseMaterialModel(
            id: '${cleanCode}_week_${m.weekNumber}',
            courseId: cleanCode,
            weekNumber: m.weekNumber,
            title: m.title,
            date: m.date,
            description: m.description,
            hasAssignment: m.hasAssignment,
            deadline: m.deadline,
            status: m.status,
            attachmentName: m.attachmentName,
            attachmentSize: m.attachmentSize,
            attachmentUrl: m.attachmentUrl,
            assignmentTitle: m.assignmentTitle,
            assignmentDescription: m.assignmentDescription,
            assignmentFileName: m.assignmentFileName,
            assignmentFileSize: m.assignmentFileSize,
            assignmentFileUrl: m.assignmentFileUrl,
            assignmentAllowedFormats: m.assignmentAllowedFormats,
            assignmentMaxSize: m.assignmentMaxSize,
          );
        }
      }
    }
    return null;
  }

  /// Save or update a course material (called when Dosen creates/updates material or assignment)
  Future<void> saveCourseMaterial({
    required String courseCode,
    required SyllabusModel material,
    String? courseTitle,
    bool? isAssignment,
    String? deadline,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser == null) {
      throw StateError('Anda harus masuk sebelum mengelola materi.');
    }
    final cleanCode = courseCode.trim().toUpperCase();
    final matId = '${cleanCode}_week_${material.weekNumber}';
    final effectiveHasAssignment = isAssignment ?? material.hasAssignment;
    final effectiveDeadline = deadline ?? material.deadline;
    final cleanTitle = material.title.replaceAll('(Ada Tugas)', '').trim();
    final normalizedMaterial = material.copyWith(
      title: cleanTitle,
      hasAssignment: effectiveHasAssignment,
      deadline: effectiveDeadline,
    );

    // Persist before changing the on-device list, so a failed insert/update
    // is shown to the lecturer instead of disappearing after a re-login.
    if (client != null) {
      final basePayload = <String, dynamic>{
        'id': matId,
        'course_code': cleanCode,
        'course_title': courseTitle ?? cleanCode,
        'week_number': normalizedMaterial.weekNumber,
        'date': normalizedMaterial.date,
        'title': normalizedMaterial.title,
        'description': normalizedMaterial.description,
        'status': normalizedMaterial.status.name,
        'is_assignment': effectiveHasAssignment,
        'deadline': effectiveDeadline,
        'created_by': client.auth.currentUser!.id,
      };
      final extendedPayload = <String, dynamic>{
        ...basePayload,
        'attachment_name': normalizedMaterial.attachmentName,
        'attachment_size': normalizedMaterial.attachmentSize,
        'attachment_url': normalizedMaterial.attachmentUrl,
        'assignment_title': normalizedMaterial.assignmentTitle,
        'assignment_description': normalizedMaterial.assignmentDescription,
        'assignment_file_name': normalizedMaterial.assignmentFileName,
        'assignment_file_size': normalizedMaterial.assignmentFileSize,
        'assignment_file_url': normalizedMaterial.assignmentFileUrl,
        'assignment_allowed_formats': normalizedMaterial.assignmentAllowedFormats,
        'assignment_max_size': normalizedMaterial.assignmentMaxSize,
      };
      try {
        await client.from('course_materials').upsert(extendedPayload);
      } on PostgrestException catch (_) {
        await client.from('course_materials').upsert(basePayload);
      }
    }

    final list = _materialsByCourse.putIfAbsent(cleanCode, () => []);
    final existingIdx = list.indexWhere((m) => m.weekNumber == normalizedMaterial.weekNumber);
    if (existingIdx >= 0) {
      list[existingIdx] = normalizedMaterial;
    } else {
      list.add(normalizedMaterial);
      list.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    }

    final matList = _courseMaterialsByCourse.putIfAbsent(cleanCode, () => []);
    final courseMat = CourseMaterialModel(
      id: matId,
      courseId: cleanCode,
      weekNumber: normalizedMaterial.weekNumber,
      title: normalizedMaterial.title,
      date: normalizedMaterial.date,
      description: normalizedMaterial.description,
      hasAssignment: effectiveHasAssignment,
      deadline: effectiveDeadline,
      status: normalizedMaterial.status,
      attachmentName: normalizedMaterial.attachmentName,
      attachmentSize: normalizedMaterial.attachmentSize,
      attachmentUrl: normalizedMaterial.attachmentUrl,
      assignmentTitle: normalizedMaterial.assignmentTitle,
      assignmentDescription: normalizedMaterial.assignmentDescription,
      assignmentFileName: normalizedMaterial.assignmentFileName,
      assignmentFileSize: normalizedMaterial.assignmentFileSize,
      assignmentFileUrl: normalizedMaterial.assignmentFileUrl,
      assignmentAllowedFormats: normalizedMaterial.assignmentAllowedFormats,
      assignmentMaxSize: normalizedMaterial.assignmentMaxSize,
    );
    final matIdx = matList.indexWhere((m) => m.weekNumber == normalizedMaterial.weekNumber);
    if (matIdx >= 0) {
      matList[matIdx] = courseMat;
    } else {
      matList.add(courseMat);
      matList.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    }

    _persistMaterials();
    _notifyMaterialsChanged();
  }

  Future<void> deleteCourseMaterial({
    required String courseCode,
    required int weekNumber,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser == null) {
      throw StateError('Anda harus masuk sebelum menghapus materi.');
    }
    final cleanCode = courseCode.trim().toUpperCase();
    final matId = '${cleanCode}_week_$weekNumber';
    if (client != null) {
      await client.from('course_materials').delete().eq('id', matId);
    }
    _materialsByCourse[cleanCode]?.removeWhere((m) => m.weekNumber == weekNumber);
    _courseMaterialsByCourse[cleanCode]?.removeWhere((m) => m.weekNumber == weekNumber);
    await _persistMaterials();
    _notifyMaterialsChanged();
  }

  /// Check if a notification is read
  bool isNotificationRead(String id) {
    return _readNotificationIds.contains(id);
  }

  /// Mark notification as read
  void markNotificationAsRead(String id) {
    final wasAdded = _readNotificationIds.add(id);
    if (_activeScreenNotificationIds != null) {
      _recomputeUnreadNotificationCount();
    } else if (wasAdded && unreadNotificationCountNotifier.value > 0) {
      unreadNotificationCountNotifier.value = unreadNotificationCountNotifier.value - 1;
    }
    _persistReadNotifications();
  }

  /// Mark all notifications as read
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
