part of 'database_service.dart';

extension DatabaseServiceCourses on DatabaseService {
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

  Future<({Uint8List bytes, String ext, String mime})> _shrinkHeaderIfSmaller(
    Uint8List fileBytes,
    String ext,
    String mime,
  ) async {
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
    DatabaseService.validateCourseHeaderFile(fileBytes, fileName);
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
      final publicUrl = client.storage.from('course-headers').getPublicUrl(path);
      seedCachedImageBytes(publicUrl, uploadBytes);
      return publicUrl;
    } on StorageException catch (e) {
      if (e.message.toLowerCase().contains('bucket') || e.statusCode == '404') {
        return 'data:$mime;base64,${base64Encode(uploadBytes)}';
      }
      rethrow;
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

    Map<String, dynamic>? raw;
    try {
      raw = await client
          .from('courses')
          .select('*, profiles:lecturer_id(nama_lengkap, avatar_url)')
          .ilike('kode_mk', cleanCode)
          .maybeSingle();
    } catch (_) {
      try {
        raw = await client
            .from('courses')
            .select()
            .ilike('kode_mk', cleanCode)
            .maybeSingle();
      } catch (_) {
        return null;
      }
    }
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(raw);
    _applyJoinedLecturerProfile(map);
    var course = CourseModel.fromJson(map);
    final currentUser = client.auth.currentUser;
    if (course.lecturer == 'Dosen Pengampu' &&
        currentUser != null &&
        course.dosenId == currentUser.id) {
      final ownName = await _resolveCurrentLecturerName(client, currentUser, null);
      if (ownName.isNotEmpty && ownName != 'Dosen Pengampu') {
        course = course.copyWith(lecturer: ownName);
      }
    }
    return course;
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
}
