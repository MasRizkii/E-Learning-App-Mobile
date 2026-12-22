import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/status_badge.dart';

class StudentScheduleScreen extends StatefulWidget {
  final List<CourseModel> courses;
  final bool isLoading;

  const StudentScheduleScreen({
    super.key,
    this.courses = const [],
    this.isLoading = false,
  });

  @override
  State<StudentScheduleScreen> createState() => _StudentScheduleScreenState();
}

class _StudentScheduleScreenState extends State<StudentScheduleScreen> {
  int _selectedDayIndex = 1; // Default Selasa (index 1)

  static const List<String> _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  static const Map<int, List<Map<String, dynamic>>> _dailySchedules = {
    0: [
      {
        'title': 'Struktur Data & Algoritma Lanjut',
        'code': 'TIK1201W',
        'time': '08:00 - 10:30 WIB',
        'room': 'Lab Jaringan 2 • Gedung C',
        'lecturer': 'Siti Rahmawati, Ph.D',
        'sks': '3 SKS',
        'status': 'Selesai',
        'isCurrent': false,
      },
      {
        'title': 'Agama & Budi Pekerti',
        'code': 'UNW1001',
        'time': '13:00 - 14:40 WIB',
        'room': 'Ruang R.201 • Gedung A',
        'lecturer': 'Drs. H. Ahmad Fauzi, M.Ag',
        'sks': '2 SKS',
        'status': 'Selesai',
        'isCurrent': false,
      },
    ],
    1: [
      {
        'title': 'Fisika Lanjut & Komputasi',
        'code': 'FIS2101W',
        'time': '08:00 - 09:40 WIB',
        'room': 'Ruang R.302 • Gedung B',
        'lecturer': 'Prof. Ir. Hendra Prasetyo',
        'sks': '3 SKS',
        'status': 'Sedang Berlangsung',
        'isCurrent': true,
      },
      {
        'title': 'Metode Numerik',
        'code': 'TIK2610W',
        'time': '10:00 - 12:30 WIB',
        'room': 'Lab Komputasi 3 • Gedung C',
        'lecturer': 'Dr. Budi Utomo',
        'sks': '3 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
      {
        'title': 'Kecerdasan Buatan & Jaringan Syaraf',
        'code': 'TIK3102W',
        'time': '13:30 - 15:10 WIB',
        'room': 'Ruang R.401 • Gedung B',
        'lecturer': 'Siti Rahmawati, Ph.D',
        'sks': '3 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    2: [
      {
        'title': 'Desain Antarmuka Pengguna (UI/UX)',
        'code': 'DKV1204W',
        'time': '09:00 - 11:30 WIB',
        'room': 'Lab Multimedia • Gedung D',
        'lecturer': 'Anissa Larasati, M.Ds',
        'sks': '2 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    3: [
      {
        'title': 'Rekayasa Perangkat Lunak',
        'code': 'TIK2304',
        'time': '08:00 - 10:30 WIB',
        'room': 'Ruang R.305 • Gedung B',
        'lecturer': 'Dr. Budi Utomo',
        'sks': '3 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    4: [
      {
        'title': 'Etika Profesi & Hukum Siber',
        'code': 'TIK3201',
        'time': '08:30 - 10:10 WIB',
        'room': 'Auditorium Utama • Gedung A',
        'lecturer': 'M. Rizki, M.Kom',
        'sks': '2 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    5: [
      {
        'title': 'Kegiatan Praktikum & Workshop Mandiri',
        'code': 'TIK-WORKSHOP',
        'time': '09:00 - 12:00 WIB',
        'room': 'Lab Komputasi Cloud',
        'lecturer': 'Tim Asisten Dosen',
        'sks': '1 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
  };

  List<Map<String, dynamic>> _schedulesForSelectedDay() {
    if (SupabaseConfig.client == null) {
      return _dailySchedules[_selectedDayIndex] ?? [];
    }
    final selectedDay = _days[_selectedDayIndex].toLowerCase();
    return widget.courses
        .where((c) => c.scheduleDay.toLowerCase() == selectedDay)
        .map(
          (c) => <String, dynamic>{
            'title': c.title,
            'code': c.code,
            'time': c.scheduleClock,
            'room': c.room,
            'lecturer': c.lecturer,
            'sks': c.sks,
            'status': 'Terjadwal',
            'isCurrent': false,
          },
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.courses.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppTopBar(
          title: 'Jadwal Kuliah',
          subtitle: 'Universitas Wahid Hasyim',
        ),
        body: ScheduleListSkeleton(),
      );
    }

    final todayList = _schedulesForSelectedDay();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppTopBar(
        title: 'Jadwal Kuliah',
        subtitle: 'Universitas Wahid Hasyim',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimensions.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySubtle,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.sync_rounded, color: AppColors.primaryDark, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sinkronisasi KRS Otomatis', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('Jadwal kuliah aktif semester ganjil 2026/2027 terhubung ke SIKADU UNWAHAS.', style: AppTypography.bodySm),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _days.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = _selectedDayIndex == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDayIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                          boxShadow: isSelected
                              ? const [
                                  BoxShadow(
                                    color: Color(0x2056C596),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            _days[index],
                            style: AppTypography.labelSm.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jadwal ${_days[_selectedDayIndex]}',
                    style: AppTypography.h2.copyWith(fontSize: 18),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: Text(
                      '${todayList.length} Kelas',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              if (todayList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                  ),
                  child: Text('Tidak ada jadwal perkuliahan di hari ini.', style: AppTypography.bodySm),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: todayList.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppDimensions.spaceMd),
                  itemBuilder: (_, index) => _ScheduleItemCard(item: todayList[index]),
                ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleItemCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _ScheduleItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isCurrent = item['isCurrent'] as bool? ?? false;
    final status = item['status'] as String? ?? '';
    final isGreenCard = isCurrent || status == 'Akan Datang';
    final isDone = status == 'Selesai';

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: isGreenCard ? AppColors.background : AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(
          color: isGreenCard ? AppColors.primary : AppColors.border,
          width: isGreenCard ? 1.5 : 1.0,
        ),
        boxShadow: isGreenCard
            ? const [
                BoxShadow(
                  color: Color(0x1056C596),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isGreenCard ? AppColors.primarySubtle : AppColors.surfaceSunken,
                  borderRadius: AppDimensions.roundedFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isGreenCard) ...[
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
                      item['time'] as String,
                      style: AppTypography.labelSm.copyWith(
                        color: isGreenCard ? AppColors.primaryDark : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDone)
                const StatusBadge(
                  label: 'Selesai',
                  variant: BadgeVariant.success,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item['title'] as String,
            style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item['room'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item['lecturer'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedFull,
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  item['sks'] as String,
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
