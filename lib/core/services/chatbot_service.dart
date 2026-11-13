import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/chat_message_model.dart';

enum ChatbotPersonaRole {
  mahasiswa,
  dosen,
}

class ChatbotService {
  final ChatbotPersonaRole personaRole;

  ChatbotService({
    this.personaRole = ChatbotPersonaRole.mahasiswa,
  });

  static final ChatbotService instance = ChatbotService();

  Future<String> askAcademicAssistant(String prompt) =>
      sendMessage(prompt: prompt);

  Future<String> sendMessage({
    required String prompt,
    List<ChatMessage> history = const [],
    String? customSystemPrompt,
  }) async {
    final trimmedPrompt = prompt.trim();
    if (trimmedPrompt.isEmpty) {
      return 'Silakan masukkan pertanyaan yang ingin Anda diskusikan.';
    }

    final client = SupabaseConfig.client;
    if (client == null) {
      return _generateLocalAcademicResponse(trimmedPrompt);
    }

    try {
      final serializedHistory = history
          .where((m) => m.text.trim().isNotEmpty)
          .take(10)
          .map((m) => {'text': m.text.trim(), 'isUser': m.isUser})
          .toList();
      final response = await client.functions.invoke(
        'chatbot',
        body: {
          'prompt': trimmedPrompt,
          'personaRole': personaRole.name,
          if (serializedHistory.isNotEmpty) 'history': serializedHistory,
        },
      );

      final data = response.data;
      if (data is Map) {
        final text = data['text']?.toString().trim();
        if (text != null && text.isNotEmpty) {
          return text;
        }
      } else if (data is String && data.trim().isNotEmpty) {
        return data.trim();
      }
      return _generateLocalAcademicResponse(trimmedPrompt);
    } on FunctionException catch (_) {
      return _generateLocalAcademicResponse(trimmedPrompt);
    } catch (_) {
      return _generateLocalAcademicResponse(trimmedPrompt);
    }
  }

  String _generateLocalAcademicResponse(String prompt) {
    final q = prompt.trim().toLowerCase();

    if (q.contains('kamu siapa') ||
        q.contains('siapa kamu') ||
        q.contains('siapa anda') ||
        q.contains('nama kamu') ||
        q.contains('kenalan') ||
        q.contains('bisa apa') ||
        q.contains('fungsi kamu') ||
        q == 'siapa') {
      return 'Halo! 👋 Saya adalah **Asisten AI Akademik Universitas Wahid Hasyim (UNWAHAS)**.\n\n'
          'Saya dirancang untuk membantu mahasiswa dan dosen dalam:\n'
          '- 📚 **Diskusi Materi Kuliah:** Menjelaskan konsep perkuliahan (seperti Metode Numerik, Pemrograman, Kecerdasan Buatan, dll.).\n'
          '- 📝 **Panduan E-Learning:** Membantu informasi seputar pengambilan KRS/kursus, format pengumpulan tugas, dan jadwal kuliah.\n'
          '- 💡 **Tips Belajar & Produktivitas:** Memberikan saran manajemen waktu dan persiapan ujian.\n\n'
          'Ada topik perkuliahan atau hal lain yang ingin kamu tanyakan hari ini?';
    }

    if (RegExp(r"^(halo|hai|hi|hei|assalamu'?alaikum|selamat\s+(pagi|siang|sore|malam)|pagi|siang|sore|malam|ping|tes|test|apa kabar)\b")
        .hasMatch(q)) {
      if (q.contains('assalamu')) {
        return "Wa'alaikumussalam warahmatullahi wabarakatuh! 👋 Kabar saya baik dan siap membantu. Ada materi kuliah, tugas, atau informasi kampus yang ingin kita diskusikan?";
      }
      if (q.contains('apa kabar')) {
        return 'Kabar saya sangat baik, terima kasih sudah bertanya! 😊 Bagaimana perkuliahanmu hari ini? Ada yang bisa saya bantu?';
      }
      return 'Halo! 👋 Senang menyapamu di E-Learning UNWAHAS. Ada pertanyaan seputar perkuliahan, tugas, atau topik umum yang ingin kamu bahas?';
    }

    if (RegExp(r'^(terima\s*kasih|makasih|thanks|thank\s*you|oke|ok|siap|mantap|baik)\b')
        .hasMatch(q)) {
      return 'Sama-sama! 😊 Senang bisa membantu. Jangan ragu untuk bertanya lagi kapan saja jika ada materi atau hal lain yang ingin didiskusikan. Semangat kuliahnya!';
    }

    if (q.contains('metode numerik') || q.contains('numerik')) {
      return '**Metode Numerik** adalah teknik penyelesaian permasalahan matematika yang diformulasikan secara numerik menggunakan operasi aritmatika dasar (+, -, ×, ÷) sehingga dapat dihitung dengan komputer.\n\n'
          '**Konsep Utama dalam Perkuliahan:**\n'
          '1. **Analisis Galat (Error):** Memahami selisih antara nilai eksak dan nilai hampiran (*galat mutlak*, *galat relatif*, dan *galat pembulatan*).\n'
          '2. **Akar Persamaan Non-Linear:** Metode Bagi Dua (*Bisection*), *Regula Falsi*, *Newton-Raphson*, dan *Secant*.\n'
          '3. **Sistem Persamaan Linear:** Eliminasi Gauss, Gauss-Jordan, dan iterasi Gauss-Seidel.\n'
          '4. **Interpolasi & Integrasi Numerik:** Polinom Lagrange/Newton serta Aturan Trapesium dan Simpson.\n\n'
          'Apakah kamu ingin contoh perhitungan langkah demi langkah untuk salah satu metode di atas?';
    }

    if (q.contains('manajemen waktu') || q.contains('tips') || q.contains('belajar')) {
      return '**Tips Manajemen Waktu & Belajar Efektif untuk Mahasiswa UNWAHAS:**\n\n'
          '1. **Prioritaskan Berdasarkan Tenggat (Matriks Eisenhower):** Kerjakan tugas dengan *deadline* terdekat di E-Learning terlebih dahulu.\n'
          '2. **Teknik Pomodoro (25/5):** Fokus belajar materi atau koding selama 25 menit, lalu istirahat 5 menit agar tidak jenuh.\n'
          '3. **Review Materi Mingguan:** Unduh slide/modul setiap selesai perkuliahan dan buat ringkasan poin penting maksimal 1 halaman.\n'
          '4. **Cek Jadwal & Notifikasi Rutin:** Pantau jadwal kuliah serta pengumuman dosen melalui menu **Jadwal** dan **Notifikasi**.\n\n'
          'Ada mata kuliah tertentu yang sedang ingin kamu susun jadwal belajarnya?';
    }

    if (q.contains('krs') || q.contains('sks') || q.contains('ambil kursus')) {
      return '**Panduan Pengambilan Kursus & SKS di E-Learning UNWAHAS:**\n\n'
          '- Buka tab **Kursus** atau menu **Kursus Program Studi** di Beranda.\n'
          '- Pilih mata kuliah yang sesuai dengan semester dan program studimu, lalu tekan **Ambil Kursus Ini**.\n'
          '- Jika mata kuliah memerlukan *Enrollment Key*, masukkan kode kunci yang diberikan oleh Dosen Pengampu; jika terbuka, kamu bisa langsung bergabung.\n'
          '- Total SKS dari seluruh mata kuliah yang kamu ambil akan otomatis dijumlahkan pada kartu **KRS Aktif** di halaman **Profil**.';
    }

    if (q.contains('tugas') || q.contains('upload') || q.contains('kumpul')) {
      return '**Cara Mengumpulkan Tugas di E-Learning UNWAHAS:**\n\n'
          '1. Buka mata kuliah pada daftar **Kursus Saya**, lalu pilih pertemuan/minggu yang memiliki penugasan.\n'
          '2. Unduh berkas soal atau instruksi yang dilampirkan dosen.\n'
          '3. Pada bagian **Pengumpulan Tugas**, unggah berkas jawabanmu (PDF/DOCX/JPG/PNG, maks. 15 MB) dan tambahkan catatan bila perlu.\n'
          '4. Tekan **Kirim Tugas**. Status akan otomatis berubah menjadi *Sudah Dikumpulkan*.';
    }

    return 'Menanggapi pertanyaanmu: **"$prompt"**\n\n'
        'Sebagai Asisten AI Akademik UNWAHAS, saya siap membantu menjawab pertanyaan umum maupun materi perkuliahan.\n\n'
        '- Jika kamu ingin bertanya tentang **fitur aplikasi** (seperti cara ambil kursus/KRS, upload tugas, atau edit profil), sebutkan saja fiturnya.\n'
        '- Jika kamu sedang mempelajari **materi mata kuliah** tertentu, sebutkan nama mata kuliah atau topiknya agar saya dapat memberikan penjelasan dan contoh yang tepat.';
  }

  void dispose() {}
}
