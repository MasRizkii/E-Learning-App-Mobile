part of 'database_service.dart';

extension DatabaseServiceMaterials on DatabaseService {
  Future<void> refreshMaterials() => _fetchSupabaseMaterials();

  Future<void> refreshMaterialsForCourse(String courseCode) async {
    final client = SupabaseConfig.client;
    if (client == null || client.auth.currentUser == null) return;
    final cleanCode = courseCode.trim().toUpperCase();
    if (cleanCode.isEmpty) return;

    try {
      final response = await client
          .from('course_materials')
          .select()
          .ilike('course_code', cleanCode)
          .order('week_number');
      _replaceMaterialsForSingleCourse(
        cleanCode,
        List<Map<String, dynamic>>.from(response),
      );
      _loadedMaterialCourseCodes.add(cleanCode);
    } catch (e) {
      debugPrint('Supabase single-course materials fetch fallback ($cleanCode): $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchRecentAcademicMaterials({int limit = 20}) async {
    final client = SupabaseConfig.client;
    if (client == null) return const [];
    final rows = await client
        .from('course_materials')
        .select('id, course_code, course_title, title, is_assignment, deadline, created_at')
        .order('created_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }

  void _upsertMaterialRowsIntoMaps(List<Map<String, dynamic>> rows) {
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
  }

  void _applySupabaseMaterialsRows(List<Map<String, dynamic>> rows) {
    _materialsByCourse.clear();
    _courseMaterialsByCourse.clear();
    _upsertMaterialRowsIntoMaps(rows);
    if (SupabaseConfig.client?.auth.currentUser != null) {
      _hasLoadedMaterials = true;
    }
    _notifyMaterialsChanged();
    _persistMaterials();
  }

  void _replaceMaterialsForSingleCourse(
    String cleanCode,
    List<Map<String, dynamic>> rows,
  ) {
    _materialsByCourse[cleanCode] = [];
    _courseMaterialsByCourse[cleanCode] = [];
    _upsertMaterialRowsIntoMaps(rows);
    _loadedMaterialCourseCodes.add(cleanCode);
    _notifyMaterialsChanged();
    _persistMaterials();
  }

  Future<void> _fetchSupabaseMaterials() async {
    final client = SupabaseConfig.client;
    if (client == null || client.auth.currentUser == null) return;

    final inFlight = _inFlightMaterialsFetch;
    if (inFlight != null) {
      return await inFlight;
    }

    final future = () async {
      try {
        // ponytail: cap full-table fetch at 300 rows; paginate by course when catalog grows.
        final response = await client
            .from('course_materials')
            .select()
            .order('week_number')
            .limit(300);
        _applySupabaseMaterialsRows(List<Map<String, dynamic>>.from(response));
      } catch (e) {
        debugPrint('Supabase materials fetch fallback: $e');
      }
    }();

    _inFlightMaterialsFetch = future;
    try {
      await future;
    } finally {
      if (identical(_inFlightMaterialsFetch, future)) {
        _inFlightMaterialsFetch = null;
      }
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
    final path =
        '${user.id}/${cleanCode}_week_${weekNumber}_${DateTime.now().millisecondsSinceEpoch}_$safeName';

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

  List<SyllabusModel> getSyllabusForCourse(String courseCode) {
    final cleanCode = courseCode.trim().toUpperCase();
    if (_materialsByCourse.containsKey(cleanCode) && _materialsByCourse[cleanCode]!.isNotEmpty) {
      return List.unmodifiable(_materialsByCourse[cleanCode]!);
    }

    if (SupabaseConfig.client != null) return const [];

    final tailored = SyllabusModel.getSyllabusForCourse(courseCode);
    _materialsByCourse[cleanCode] = List.from(tailored);
    return List.unmodifiable(_materialsByCourse[cleanCode]!);
  }

  CourseMaterialModel _syllabusToCourseMaterial(String cleanCode, SyllabusModel m) {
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
          return _syllabusToCourseMaterial(cleanCode, m);
        }
      }
    }
    return null;
  }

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
    final courseMat = _syllabusToCourseMaterial(cleanCode, normalizedMaterial);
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
}
