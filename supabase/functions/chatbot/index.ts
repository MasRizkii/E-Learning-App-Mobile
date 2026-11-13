import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

function generateAcademicFallback(prompt: string): string {
  const q = prompt.trim().toLowerCase();

  // 1. Pertanyaan identitas / "kamu siapa" / kapabilitas AI
  if (
    q.includes("kamu siapa") ||
    q.includes("siapa kamu") ||
    q.includes("siapa anda") ||
    q.includes("nama kamu") ||
    q.includes("kenalan") ||
    q.includes("bisa apa") ||
    q.includes("fungsi kamu") ||
    q === "siapa"
  ) {
    return (
      "Halo! 👋 Saya adalah **Asisten AI Akademik Universitas Wahid Hasyim (UNWAHAS)**.\n\n" +
      "Saya dirancang untuk membantu mahasiswa dan dosen dalam:\n" +
      "- 📚 **Diskusi Materi Kuliah:** Menjelaskan konsep perkuliahan (seperti Metode Numerik, Pemrograman, Kecerdasan Buatan, dll.).\n" +
      "- 📝 **Panduan E-Learning:** Membantu informasi seputar pengambilan KRS/kursus, format pengumpulan tugas, dan jadwal kuliah.\n" +
      "- 💡 **Tips Belajar & Produktivitas:** Memberikan saran manajemen waktu dan persiapan ujian.\n\n" +
      "Ada topik perkuliahan atau hal lain yang ingin kamu tanyakan hari ini?"
    );
  }

  // 2. Sapaan / Greetings
  if (
    /^(halo|hai|hi|hei|assalamu'?alaikum|selamat\s+(pagi|siang|sore|malam)|pagi|siang|sore|malam|ping|tes|test|apa kabar)\b/.test(
      q,
    )
  ) {
    if (q.includes("assalamu")) {
      return "Wa'alaikumussalam warahmatullahi wabarakatuh! 👋 Kabar saya baik dan siap membantu. Ada materi kuliah, tugas, atau informasi kampus yang ingin kita diskusikan?";
    }
    if (q.includes("apa kabar")) {
      return "Kabar saya sangat baik, terima kasih sudah bertanya! 😊 Bagaimana perkuliahanmu hari ini? Ada yang bisa saya bantu?";
    }
    return "Halo! 👋 Senang menyapamu di E-Learning UNWAHAS. Ada pertanyaan seputar perkuliahan, tugas, atau topik umum yang ingin kamu bahas?";
  }

  // 3. Ucapan terima kasih / konfirmasi singkat
  if (
    /^(terima\s*kasih|makasih|thanks|thank\s*you|oke|ok|siap|mantap|baik)\b/.test(
      q,
    )
  ) {
    return "Sama-sama! 😊 Senang bisa membantu. Jangan ragu untuk bertanya lagi kapan saja jika ada materi atau hal lain yang ingin didiskusikan. Semangat kuliahnya!";
  }

  if (q.includes("metode numerik") || q.includes("numerik")) {
    return (
      "**Metode Numerik** adalah teknik penyelesaian permasalahan matematika yang diformulasikan secara numerik menggunakan operasi aritmatika dasar (+, -, ×, ÷) sehingga dapat dihitung dengan komputer.\n\n" +
      "**Konsep Utama dalam Perkuliahan:**\n" +
      "1. **Analisis Galat (Error):** Memahami selisih antara nilai eksak dan nilai hampiran (*galat mutlak*, *galat relatif*, dan *galat pembulatan*).\n" +
      "2. **Akar Persamaan Non-Linear:** Metode Bagi Dua (*Bisection*), *Regula Falsi*, *Newton-Raphson*, dan *Secant*.\n" +
      "3. **Sistem Persamaan Linear:** Eliminasi Gauss, Gauss-Jordan, dan iterasi Gauss-Seidel.\n" +
      "4. **Interpolasi & Integrasi Numerik:** Polinom Lagrange/Newton serta Aturan Trapesium dan Simpson.\n\n" +
      "Apakah kamu ingin contoh perhitungan langkah demi langkah untuk salah satu metode di atas?"
    );
  }

  if (q.includes("manajemen waktu") || q.includes("tips") || q.includes("belajar")) {
    return (
      "**Tips Manajemen Waktu & Belajar Efektif untuk Mahasiswa UNWAHAS:**\n\n" +
      "1. **Prioritaskan Berdasarkan Tenggat (Matriks Eisenhower):** Kerjakan tugas dengan *deadline* terdekat di E-Learning terlebih dahulu.\n" +
      "2. **Teknik Pomodoro (25/5):** Fokus belajar materi atau koding selama 25 menit, lalu istirahat 5 menit agar tidak jenuh.\n" +
      "3. **Review Materi Mingguan:** Unduh slide/modul setiap selesai perkuliahan dan buat ringkasan poin penting maksimal 1 halaman.\n" +
      "4. **Cek Jadwal & Notifikasi Rutin:** Pantau jadwal kuliah serta pengumuman dosen melalui menu **Jadwal** dan **Notifikasi**.\n\n" +
      "Ada mata kuliah tertentu yang sedang ingin kamu susun jadwal belajarnya?"
    );
  }

  if (q.includes("krs") || q.includes("sks") || q.includes("ambil kursus")) {
    return (
      "**Panduan Pengambilan Kursus & SKS di E-Learning UNWAHAS:**\n\n" +
      "- Buka tab **Kursus** atau tekan tombol **Ambil Kursus** di Beranda.\n" +
      "- Pilih mata kuliah yang sesuai dengan semester dan program studimu, lalu tekan **Ambil Kursus Ini**.\n" +
      "- Jika mata kuliah memerlukan *Enrollment Key*, masukkan kode kunci yang diberikan oleh Dosen Pengampu; jika terbuka, kamu bisa langsung bergabung.\n" +
      "- Total SKS dari seluruh mata kuliah yang kamu ambil akan otomatis dijumlahkan pada kartu **KRS Aktif** di halaman **Profil**."
    );
  }

  if (q.includes("tugas") || q.includes("upload") || q.includes("kumpul")) {
    return (
      "**Cara Mengumpulkan Tugas di E-Learning UNWAHAS:**\n\n" +
      "1. Buka mata kuliah pada daftar **Kursus Saya**, lalu pilih pertemuan/minggu yang memiliki penugasan.\n" +
      "2. Unduh berkas soal atau instruksi yang dilampirkan dosen.\n" +
      "3. Pada bagian **Pengumpulan Tugas**, unggah berkas jawabanmu (PDF/DOCX/JPG/PNG, maks. 15 MB) dan tambahkan catatan bila perlu.\n" +
      "4. Tekan **Kirim Tugas**. Status akan otomatis berubah menjadi *Sudah Dikumpulkan*."
    );
  }

  return (
    `Menanggapi pertanyaanmu: **"${prompt.trim()}"**\n\n` +
    "Sebagai Asisten AI Akademik UNWAHAS, saya siap membantu menjawab pertanyaan umum maupun materi perkuliahan.\n\n" +
    "- Jika kamu ingin bertanya tentang **fitur aplikasi** (seperti cara ambil kursus/KRS, upload tugas, atau edit profil), sebutkan saja fiturnya.\n" +
    "- Jika kamu sedang mempelajari **materi mata kuliah** tertentu, sebutkan nama mata kuliah atau topiknya agar saya dapat memberikan penjelasan dan contoh yang tepat.\n\n" +
    "Catatan: Untuk mengaktifkan jawaban AI generatif penuh tanpa batas topik, pastikan variabel `GEMINI_API_KEY` telah diatur pada *Edge Function Secrets* di Dashboard Supabase."
  );
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method Not Allowed" }), {
      status: 405,
      headers: corsHeaders,
    });
  }

  try {
    const body = await request.json().catch(() => ({}));
    const prompt = typeof body?.prompt === "string" ? body.prompt.trim() : "";
    if (!prompt) {
      return new Response(
        JSON.stringify({ error: "Prompt tidak boleh kosong." }),
        { status: 400, headers: corsHeaders },
      );
    }

    const geminiKey = Deno.env.get("GEMINI_API_KEY")?.trim() ?? "";
    if (!geminiKey) {
      return new Response(
        JSON.stringify({
          text: generateAcademicFallback(prompt),
          source: "fallback_missing_secret",
        }),
        { status: 200, headers: corsHeaders },
      );
    }

    const personaRole =
      typeof body?.personaRole === "string" ? body.personaRole.trim().toLowerCase() : "mahasiswa";
    const roleHint =
      personaRole === "dosen"
        ? "Pengguna saat ini berperan sebagai Dosen UNWAHAS. Bantu kebutuhan pengajaran, penyusunan silabus, evaluasi tugas, maupun pertanyaan umum."
        : "Pengguna saat ini berperan sebagai Mahasiswa UNWAHAS. Bantu menjelaskan materi kuliah, persiapan tugas/ujian, fitur E-Learning, maupun pertanyaan umum.";

    const systemInstruction =
      "Anda adalah Asisten AI Akademik resmi Universitas Wahid Hasyim (UNWAHAS). " +
      roleHint +
      " Jawablah dalam Bahasa Indonesia yang alami, informatif, sopan, terstruktur, dan relevan dengan pertanyaan pengguna. " +
      "Untuk pertanyaan santai atau umum (misalnya 'kamu siapa', perkenalan, atau topik pengetahuan umum), jawab langsung secara wajar dan membantu tanpa memaksakan bahasan mata kuliah tertentu jika tidak ditanyakan.";

    const rawHistory = Array.isArray(body?.history) ? body.history : [];
    const contents: Array<{ role: string; parts: Array<{ text: string }> }> = [];
    for (const item of rawHistory.slice(-10)) {
      const text = typeof item?.text === "string" ? item.text.trim() : "";
      if (!text) continue;
      const role = item?.isUser ? "user" : "model";
      contents.push({ role, parts: [{ text }] });
    }
    contents.push({ role: "user", parts: [{ text: prompt }] });

    const requestPayload = JSON.stringify({
      system_instruction: {
        parts: [{ text: systemInstruction }],
      },
      contents,
    });

    const encodedKey = encodeURIComponent(geminiKey);
    const models = [
      "gemini-3.8-flash",
      "gemini-3.6-flash",
      "gemini-3.5-flash",
      "gemini-3-flash-preview",
      "gemini-flash-lite-latest",
      "gemini-3.5-flash-lite",
    ];

    const endpoints: string[] = [];
    for (const model of models) {
      endpoints.push(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${encodedKey}`,
      );
    }

    for (const url of endpoints) {
      try {
        const upstream = await fetch(url, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: requestPayload,
        });
        if (upstream.ok) {
          const data = await upstream.json();
          const parts = data?.candidates?.[0]?.content?.parts;
          const text = Array.isArray(parts)
            ? parts
                .map((part) => (typeof part?.text === "string" ? part.text : ""))
                .filter((segment) => segment.trim().length > 0)
                .join("\n")
                .trim()
            : "";
          if (text.length > 0) {
            return new Response(
              JSON.stringify({ text, source: "gemini" }),
              { status: 200, headers: corsHeaders },
            );
          }
        } else {
          console.warn(
            "Gemini upstream non-OK:",
            upstream.status,
            url.split("?")[0],
          );
        }
      } catch (err) {
        console.warn("Gemini upstream error:", err);
      }
    }

    return new Response(
      JSON.stringify({
        text: generateAcademicFallback(prompt),
        source: "fallback_upstream_failed",
      }),
      { status: 200, headers: corsHeaders },
    );
  } catch (_err) {
    return new Response(
      JSON.stringify({
        text: generateAcademicFallback("materi perkuliahan"),
        source: "fallback_exception",
      }),
      { status: 200, headers: corsHeaders },
    );
  }
});
