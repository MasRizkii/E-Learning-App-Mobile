import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';

class DosenScheduleItem {
  final String time;
  final String courseTitle;
  final String courseCode;
  final String room;
  final String classGroup;
  final String studentCount;
  final bool isOngoing;

  const DosenScheduleItem({
    required this.time,
    required this.courseTitle,
    required this.courseCode,
    required this.room,
    required this.classGroup,
    required this.studentCount,
    this.isOngoing = false,
  });
}

class DosenScheduleScreen extends StatefulWidget {
  final List<CourseModel> courses;
  final bool isLoading;

  const DosenScheduleScreen({
    super.key,
    this.courses = const [],
    this.isLoading = false,
  });

  @override
  State<DosenScheduleScreen> createState() => _DosenScheduleScreenState();
}

class _DosenScheduleScreenState extends State<DosenScheduleScreen> {
  final List<String> _days = const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  String _selectedDay = 'Selasa';

  Map<String, List<DosenScheduleItem>> get _schedulesByDay {
    final schedules = <String, List<DosenScheduleItem>>{};
    for (final course in widget.courses) {
      final pieces = course.scheduleTime.split(',');
      final day = pieces.isNotEmpty ? pieces.first.trim() : 'Senin';
      final time = pieces.length > 1 ? pieces.sublist(1).join(',').trim() : course.scheduleTime;
      if (_days.contains(day)) {
        schedules.putIfAbsent(day, () => []).add(DosenScheduleItem(
          time: time,
          courseTitle: course.title,
          courseCode: course.code,
          room: course.room.isNotEmpty ? course.room : 'Ruang belum ditentukan',
          classGroup: 'Kelas Aktif',
          studentCount: '${course.studentCount} Mahasiswa',
        ));
      }
    }
    return schedules;
  }

  /*
    'Senin': [
      DosenScheduleItem(
        time: '08:00 - 09:40 WIB',
        courseTitle: 'Algoritma & Pemrograman',
        courseCode: 'TIK1101',
        room: 'Lab Komputer 1',
        classGroup: 'Kelas A',
        studentCount: '45 Mahasiswa',
        isOngoing: false,
      ),
      DosenScheduleItem(
        time: '10:00 - 11:40 WIB',
        courseTitle: 'Rekayasa Perangkat Lunak',
        courseCode: 'RPL2401W',
        room: 'Ruang R.201 • Gedung A',
        classGroup: 'Kelas B',
        studentCount: '38 Mahasiswa',
        isOngoing: false,
      ),
    ],
    'Selasa': [
      DosenScheduleItem(
        time: '08:00 - 09:40 WIB',
        courseTitle: 'Fisika Lanjut & Komputasi',
        courseCode: 'FIS2101W',
        room: 'Ruang R.302 • Gedung B',
        classGroup: 'Kelas Bersama',
        studentCount: '48 Mahasiswa',
        isOngoing: true,
      ),
      DosenScheduleItem(
        time: '10:00 - 11:40 WIB',
        courseTitle: 'Metode Numerik',
        courseCode: 'TIK2610W',
        room: 'Lab Komputasi 3',
        classGroup: 'Kelas A',
        studentCount: '42 Mahasiswa',
        isOngoing: false,
      ),
      DosenScheduleItem(
        time: '13:30 - 15:30 WIB',
        courseTitle: 'Bimbingan Skripsi & Riset',
        courseCode: 'TIK4001',
        room: 'Ruang Dosen 204',
        classGroup: 'Bimbingan',
        studentCount: '6 Mahasiswa',
        isOngoing: false,
      ),
    ],
    'Rabu': [
      DosenScheduleItem(
        time: '08:00 - 10:30 WIB',
        courseTitle: 'Kecerdasan Buatan',
        courseCode: 'TIK3102W',
        room: 'Lab AI & Data Science',
        classGroup: 'Kelas Bersama',
        studentCount: '50 Mahasiswa',
        isOngoing: false,
      ),
      DosenScheduleItem(
        time: '13:00 - 14:40 WIB',
        courseTitle: 'Keamanan Siber & Kriptografi',
        courseCode: 'TIK3201',
        room: 'Ruang R.305 • Gedung C',
        classGroup: 'Kelas Reguler',
        studentCount: '35 Mahasiswa',
        isOngoing: false,
      ),
    ],
    'Kamis': [
      DosenScheduleItem(
        time: '09:00 - 11:30 WIB',
        courseTitle: 'Desain Antarmuka Pengguna',
        courseCode: 'DKV1204W',
        room: 'Ruang Multimedia Lab',
        classGroup: 'Kelas A',
        studentCount: '40 Mahasiswa',
        isOngoing: false,
      ),
      DosenScheduleItem(
        time: '13:00 - 15:00 WIB',
        courseTitle: 'Rapat Kurikulum Program Studi',
        courseCode: 'PRODI-TI',
        room: 'Ruang Rapat Dekanat Lantai 3',
        classGroup: 'Internal Dosen',
        studentCount: '15 Dosen',
        isOngoing: false,
      ),
    ],
    'Jumat': [
      DosenScheduleItem(
        time: '08:00 - 09:40 WIB',
        courseTitle: 'Etika Profesi & Komunikasi',
        courseCode: 'TIK1202',
        room: 'Ruang R.102 • Gedung A',
        classGroup: 'Kelas B',
        studentCount: '44 Mahasiswa',
        isOngoing: false,
      ),
      DosenScheduleItem(
        time: '10:00 - 11:30 WIB',
        courseTitle: 'Konsultasi Perwalian & KRS',
        courseCode: 'WALI-AKD',
        room: 'Ruang Dosen 204',
        classGroup: 'Mahasiswa Bimbingan',
        studentCount: '24 Mahasiswa',
        isOngoing: false,
      ),
    ],
    'Sabtu': [
      DosenScheduleItem(
        time: '09:00 - 12:00 WIB',
        courseTitle: 'Pengabdian Masyarakat & Workshop',
        courseCode: 'ABDIMAS',
        room: 'Aula Utama Kampus 1',
        classGroup: 'Umum & Mahasiswa',
        studentCount: '120 Peserta',
        isOngoing: false,
      ),
    ],
  };
  */

  static const _topBar = AppTopBar(
    title: 'Jadwal Mengajar',
    subtitle: 'Universitas Wahid Hasyim',
    useSafeArea: false,
  );

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.courses.isEmpty) {
      return Container(
        color: AppColors.background,
        width: double.infinity,
        height: double.infinity,
        child: const Column(
          children: [
            _topBar,
            Expanded(child: ScheduleListSkeleton()),
          ],
        ),
      );
    }

    final currentSchedules = _schedulesByDay[_selectedDay] ?? [];

    return Container(
      color: AppColors.background,
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          _topBar,
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Semester Ganjil 2026/2027',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                          Text(
                            'Jadwal Hari $_selectedDay',
                            style: AppTypography.labelLg.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          '${currentSchedules.length} Mata Kuliah',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // HORIZONTAL DAY SELECTION TABS (Senin - Sabtu)
                  GestureDetector(
                    onHorizontalDragEnd: (details) {
                      final velocity = details.primaryVelocity ?? 0;
                      if (velocity == 0) return;
                      setState(() {
                        final index = _days.indexOf(_selectedDay);
                        final next = velocity < 0 ? index + 1 : index - 1;
                        if (next >= 0 && next < _days.length) _selectedDay = _days[next];
                      });
                    },
                    child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: _days.map((day) {
                        final isSelected = day == _selectedDay;
                        final count = _schedulesByDay[day]?.length ?? 0;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            borderRadius: AppDimensions.roundedFull,
                            onTap: () => setState(() => _selectedDay = day),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : AppColors.surface,
                                borderRadius: AppDimensions.roundedFull,
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : AppColors.border,
                                  width: isSelected ? 1.5 : 1.0,
                                ),
                                boxShadow: isSelected
                                    ? const [
                                        BoxShadow(
                                          color: Color(0x2556C596),
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    day,
                                    style: AppTypography.labelSm.copyWith(
                                      color: isSelected ? Colors.white : AppColors.textPrimary,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white.withAlpha(50) : AppColors.surfaceSunken,
                                      borderRadius: AppDimensions.roundedFull,
                                    ),
                                    child: Text(
                                      '$count',
                                      style: AppTypography.labelSm.copyWith(
                                        color: isSelected ? Colors.white : AppColors.textSecondary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Summary Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: AppDimensions.roundedMd,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.school_rounded, color: AppColors.primaryDark, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${currentSchedules.length} Sesi Perkuliahan Terjadwal di Hari $_selectedDay',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Schedule Timeline Cards
                  if (currentSchedules.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            const Icon(Icons.event_busy_rounded, size: 48, color: AppColors.textTertiary),
                            const SizedBox(height: 8),
                            Text('Tidak ada jadwal di hari $_selectedDay', style: AppTypography.h2.copyWith(fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('Dosen dapat memanfaatkan waktu untuk riset atau persiapan modul.', style: AppTypography.bodySm),
                          ],
                        ),
                      ),
                    )
                  else
                    for (int index = 0; index < currentSchedules.length; index++) ...[
                      if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                      _buildScheduleCard(context, currentSchedules[index]),
                    ],

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context, DosenScheduleItem item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(
          color: item.isOngoing ? AppColors.primary : AppColors.border,
          width: item.isOngoing ? 1.5 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.dosenCourseDetail,
              arguments: {
                'courseName': item.courseTitle,
                'courseCode': item.courseCode,
                'sks': '3 SKS',
              },
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: item.isOngoing ? AppColors.primarySubtle : AppColors.surfaceSunken,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.isOngoing) ...[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            item.time,
                            style: AppTypography.labelSm.copyWith(
                              color: item.isOngoing ? AppColors.primaryDark : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Text(
                        item.classGroup,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Text(
                  item.courseTitle,
                  style: AppTypography.h2.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  item.courseCode,
                  style: AppTypography.labelSm.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                // Meta details box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppDimensions.roundedSm,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.room,
                          style: AppTypography.bodySm.copyWith(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.people_alt_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(item.studentCount, style: AppTypography.bodySm.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
