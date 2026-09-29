import 'package:flutter/material.dart';

class ScheduleModel {
  final String time;
  final String title;
  final String room;
  final String lecturer;
  final String status;
  final String sks;
  final bool isCurrent;
  final IconData icon;

  const ScheduleModel({
    required this.time,
    required this.title,
    required this.room,
    required this.lecturer,
    required this.status,
    required this.sks,
    this.isCurrent = false,
    this.icon = Icons.school_rounded,
  });

  static const List<ScheduleModel> dummyToday = [
    ScheduleModel(
      time: '08:00 - 09:40',
      title: 'Fisika Lanjut & Komputasi',
      room: 'Ruang R.302 • Gedung B',
      lecturer: 'Prof. Ir. Hendra Prasetyo',
      status: 'Sedang Berlangsung',
      sks: '3 SKS',
      isCurrent: true,
      icon: Icons.school_rounded,
    ),
    ScheduleModel(
      time: '10:00 - 11:40 WIB',
      title: 'Kecerdasan Buatan',
      room: 'Lab Komputer 2',
      lecturer: 'Siti Rahmawati, Ph.D',
      status: 'Berikutnya',
      sks: '3 SKS',
      isCurrent: false,
      icon: Icons.schedule_rounded,
    ),
    ScheduleModel(
      time: '13:30 - 15:10 WIB',
      title: 'Desain Antarmuka Pengguna',
      room: 'Ruang Multimedia',
      lecturer: 'Anissa Larasati, M.Ds',
      status: 'Siang Nanti',
      sks: '2 SKS',
      isCurrent: false,
      icon: Icons.palette_rounded,
    ),
  ];
}
