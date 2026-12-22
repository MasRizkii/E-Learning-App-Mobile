part of 'database_service.dart';

const Set<String> _seedSubmissionIds = {'sub_001', 'sub_002', 'sub_003'};

extension DatabaseServiceSubmissions on DatabaseService {
  Future<void> _fetchSupabaseSubmissions() async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    final inFlight = _inFlightSubmissionsFetch;
    if (inFlight != null) {
      return await inFlight;
    }

    final future = () async {
      try {
        // ponytail: cap full-table fetch at 300 rows; filter by course/page if submissions grow.
        final response = await client
            .from('submissions')
            .select()
            .order('created_at', ascending: false)
            .limit(300);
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
    }();

    _inFlightSubmissionsFetch = future;
    try {
      await future;
    } finally {
      if (identical(_inFlightSubmissionsFetch, future)) {
        _inFlightSubmissionsFetch = null;
      }
    }
  }

  String _buildKey(String courseCode, String? topicTitle, String? weekLabel) {
    final cleanCourse = courseCode.trim().toUpperCase();
    final cleanTopic = (topicTitle ?? '').trim().toLowerCase();
    final cleanWeek = (weekLabel ?? '').trim().toLowerCase();
    return '$cleanCourse|$cleanTopic|$cleanWeek';
  }

  String _normalizeMaterialKey(String materialId) => 'mat:${materialId.trim().toUpperCase()}';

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
    if (changed) _persistSubmittedKeys();
  }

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

  bool isAssignmentSubmitted({
    required String courseCode,
    String? topicTitle,
    String? weekLabel,
    String? materialId,
  }) {
    final cleanCourse = courseCode.trim().toUpperCase();
    if (_submittedKeys.contains(_buildKey(cleanCourse, topicTitle, weekLabel))) return true;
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
      if (weekNum != null && _extractWeekNumber(s.weekLabel) == weekNum) return true;
      if (topicTitle != null &&
          topicTitle.trim().isNotEmpty &&
          s.weekLabel.toLowerCase().contains(topicTitle.trim().toLowerCase())) {
        return true;
      }
    }
    return false;
  }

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
      if (s.courseCode.trim().toUpperCase() != cleanCourse) return false;
      if (materialId != null &&
          materialId.trim().isNotEmpty &&
          s.materialId.trim().toUpperCase() == materialId.trim().toUpperCase()) {
        return true;
      }
      if (weekNumber != null && _extractWeekNumber(s.weekLabel) == weekNumber) return true;
      if (topicTitle != null && topicTitle.isNotEmpty) {
        return s.weekLabel.toLowerCase().contains(topicTitle.toLowerCase());
      }
      return true;
    });
    return matches.isNotEmpty ? matches.first : null;
  }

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

  int getPendingCount({String? courseCode}) {
    return _submissions.where((s) {
      if (courseCode != null &&
          s.courseCode.trim().toUpperCase() != courseCode.trim().toUpperCase()) {
        return false;
      }
      return !s.isGraded;
    }).length;
  }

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
      final currentProfile =
          AuthService.instance.cachedProfile ?? await AuthService.instance.currentProfile();
      toPersist = submission.copyWith(
        userId: user.id,
        studentName: submission.studentName.trim().isNotEmpty &&
                submission.studentName != 'Mahasiswa UNWAHAS'
            ? submission.studentName
            : (currentProfile?.namaLengkap.isNotEmpty == true
                ? currentProfile!.namaLengkap
                : submission.studentName),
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

    final topic = _extractTopicFromWeekLabel(toPersist.weekLabel);
    markAssignmentSubmitted(
      courseCode: toPersist.courseCode,
      topicTitle: topic.isNotEmpty ? topic : toPersist.weekLabel,
      weekLabel: toPersist.weekLabel,
      materialId: toPersist.materialId,
    );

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
      _submissions[idx] = _submissions[idx].copyWith(
        grade: grade,
        feedback: feedback,
        gradedAt: now,
      );
      await _persistSubmissions();
      _notifySubmissionsChanged();
    }
  }
}
