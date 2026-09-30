import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_logo.dart';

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
  const DosenScheduleScreen({super.key});

  @override
  State<DosenScheduleScreen> createState() => _DosenScheduleScreenState();
}

class _DosenScheduleScreenState extends State<DosenScheduleScreen> {
  DateTime _selectedDate = DateTime(2026, 9, 8); // Default 8 Sep 2026 (Selasa)

  final List<DosenScheduleItem> _schedules = const [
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
  ];

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Senin';
      case 2:
        return 'Selasa';
      case 3:
        return 'Rabu';
      case 4:
        return 'Kamis';
      case 5:
        return 'Jumat';
      case 6:
        return 'Sabtu';
      default:
        return 'Minggu';
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[(month - 1) % 12];
  }

  void _openDatePicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2026, 8, 1),
      lastDate: DateTime(2027, 2, 28),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Menampilkan jadwal untuk ${_getDayName(picked.weekday)}, ${picked.day} ${_getMonthName(picked.month)} ${picked.year}'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          const AppLogo(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jadwal Mengajar',
                  style: AppTypography.h2.copyWith(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Universitas Wahid Hasyim',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, color: AppColors.primaryDark),
            tooltip: 'Pilih Tanggal / Kalender',
            onPressed: _openDatePicker,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          ),
          const SizedBox(width: 4),
          const CircleAvatar(
            radius: 16,
            backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100&auto=format&fit=crop&q=80'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Generate surrounding week dates around the active week
    final monday = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    final weekDates = List.generate(6, (index) => monday.add(Duration(days: index)));

    final dayName = _getDayName(_selectedDate.weekday);
    final monthName = _getMonthName(_selectedDate.month);

    return Container(
      color: AppColors.background,
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Semester Ganjil 2026/2027',
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          '$dayName, ${_selectedDate.day} $monthName ${_selectedDate.year}',
                          style: AppTypography.labelLg.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Active Interactive DatePicker Button
                  ElevatedButton.icon(
                    onPressed: _openDatePicker,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primarySubtle,
                      foregroundColor: AppColors.primaryDark,
                      elevation: 0,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedFull,
                      ),
                    ),
                    icon: const Icon(Icons.date_range_rounded, size: 16, color: AppColors.primaryDark),
                    label: Text(
                      'Kalender',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // ENLARGED HORIZONTAL DATE STRIP
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: weekDates.map((date) {
                    final isSelected = date.year == _selectedDate.year &&
                        date.month == _selectedDate.month &&
                        date.day == _selectedDate.day;
                    final isToday = date.day == 8 && date.month == 9 && date.year == 2026;
                    final shortDay = _getDayName(date.weekday).substring(0, 3).toUpperCase();
                    final shortMonth = _getMonthName(date.month);

                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _selectedDate = date),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 66,
                          height: 94,
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    colors: [Color(0xFF56C596), Color(0xFF2E8B57)],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  )
                                : null,
                            color: isSelected ? null : AppColors.surface,
                            borderRadius: AppDimensions.roundedMd,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : isToday
                                      ? AppColors.primary
                                      : AppColors.border,
                              width: isToday && !isSelected ? 1.5 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? const [
                                    BoxShadow(
                                      color: Color(0x3556C596),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    shortDay,
                                    style: AppTypography.labelSm.copyWith(
                                      color: isSelected ? Colors.white.withAlpha(220) : AppColors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${date.day}',
                                    style: AppTypography.h1.copyWith(
                                      color: isSelected ? Colors.white : AppColors.textPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    shortMonth,
                                    style: AppTypography.labelSm.copyWith(
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                      fontSize: 10,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              if (isToday)
                                Positioned(
                                  top: 6,
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white : AppColors.primary,
                                      shape: BoxShape.circle,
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

              const SizedBox(height: AppDimensions.space2Xl),

              // Summary Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_available_rounded, color: AppColors.primaryDark, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${_schedules.length} Sesi Terjadwal',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '$dayName, ${_selectedDate.day} $monthName ${_selectedDate.year}',
                      style: AppTypography.bodySm.copyWith(color: AppColors.primaryDark, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Schedule Timeline Cards
              for (int index = 0; index < _schedules.length; index++) ...[
                if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                _buildScheduleCard(context, _schedules[index]),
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
        border: Border(
          left: BorderSide(
            color: item.isOngoing ? AppColors.primary : AppColors.primarySubtle,
            width: 5,
          ),
          top: BorderSide(color: item.isOngoing ? AppColors.primary : AppColors.border, width: item.isOngoing ? 1.5 : 1.0),
          right: BorderSide(color: item.isOngoing ? AppColors.primary : AppColors.border, width: item.isOngoing ? 1.5 : 1.0),
          bottom: BorderSide(color: item.isOngoing ? AppColors.primary : AppColors.border, width: item.isOngoing ? 1.5 : 1.0),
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
