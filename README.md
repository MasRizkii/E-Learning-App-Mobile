# E-Learning Kampus

Aplikasi Flutter untuk pembelajaran mahasiswa dan pengajar UNWAHAS.

## Konfigurasi aman

Jangan simpan kunci Gemini atau kredensial layanan lain di aplikasi Flutter.
Sediakan konfigurasi Supabase ketika menjalankan aplikasi:

```sh
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Terapkan seluruh berkas pada `supabase/migrations/`, kemudian deploy Edge
Function chatbot dan simpan kunci Gemini hanya sebagai secret server:

```sh
supabase functions deploy chatbot
supabase secrets set GEMINI_API_KEY=YOUR_ROTATED_GEMINI_KEY
```

Buat pengguna melalui Supabase Auth. Trigger migrasi membuat profil berperan
`mahasiswa`; tetapkan `role = 'dosen'` hanya melalui dashboard/admin backend.
RLS membatasi mahasiswa pada submission miliknya sendiri, sementara dosen dapat
menilai submission dan mengelola materi.

> Kunci Gemini yang pernah dikomit harus dihapus/revokasi pada Google AI Studio
> sebelum deployment. Riwayat Git juga perlu dipindai atau dibersihkan bila
> repositori pernah dipublikasikan.

## Validasi

```sh
flutter analyze
flutter test
```
