---
name: E-Learning Kampus
description: Spesifikasi sistem desain aplikasi mobile E-Learning Kampus berbasis Flutter untuk mahasiswa.
colors:
  primary: "#56C596" # Mint green - CTA utama, ikon aktif, aksen brand
  primary-subtle: "#E6F7F0" # Mint sangat muda - untuk background badge/tag mata kuliah
  background: "#FFFFFF" # Canvas - putih murni untuk layar utama
  surface: "#F3F4F6" # Light gray - background untuk card, form, dan input field
  surface-sunken: "#E5E7EB" # Area inset seperti baris lampiran file di dalam card
  text-primary: "#111827" # Near-black - untuk H1, H2, dan body text utama
  text-secondary: "#6B7280" # Medium gray - untuk caption, tanggal, dan nama dosen
  border: "#E5E7EB" # Garis pemisah hairline
  success-bg: "#D1FAE5"
  success-text: "#059669"
  warning-bg: "#FEF3C7"
  warning-text: "#D97706"
  error-bg: "#FEE2E2"
  error-text: "#DC2626"
typography:
  fontFamily: "Inter" # Pengganti SF Pro yang optimal untuk lintas platform/Flutter
  h1:
    fontFamily: "{typography.fontFamily}"
    fontSize: 1.75rem # 28px
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: -0.01em
  h2:
    fontFamily: "{typography.fontFamily}"
    fontSize: 1.25rem # 20px
    fontWeight: 600
    lineHeight: 1.3
  body-md:
    fontFamily: "{typography.fontFamily}"
    fontSize: 0.875rem # 14px
    fontWeight: 400
    lineHeight: 1.6
  label-sm:
    fontFamily: "{typography.fontFamily}"
    fontSize: 0.75rem # 12px
    fontWeight: 500
rounded:
  sm: 8px # Input text, textarea, tombol sekunder, row file
  md: 12px # Card standar, bento box
  lg: 16px # Card area dropzone upload, dialog modal
  full: 9999px # Tombol utama, badge status, avatar, tombol back
spacing:
  xs: 4px
  sm: 8px # Jarak antar teks (judul ke deskripsi)
  md: 12px # Padding internal row kecil
  lg: 16px # Gap antar card (Material list)
  xl: 20px # Padding internal material card
  2xl: 24px # Margin kiri/kanan layar utama (layar HP)
  3xl: 32px # Spacing antar section besar
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.background}"
    rounded: "{rounded.full}"
    padding: "14px 24px"
    width: "100%"
  input-field:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.sm}"
    padding: "14px 16px"
  weekly-card-simple:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.md}"
    padding: "{spacing.xl}"
    display: "flex"
    alignItems: "center" # Untuk menyeimbangkan chevron icon
  file-attachment-row:
    backgroundColor: "{colors.background}"
    border: "1px solid {colors.border}"
    rounded: "{rounded.sm}"
    padding: "8px 12px"
  submission-textarea:
    backgroundColor: "{colors.surface}"
    border: "1px solid {colors.border}"
    rounded: "{rounded.sm}"
    padding: "12px 16px"
    minHeight: "100px"
  file-dropzone:
    backgroundColor: "{colors.surface}"
    border: "2px dashed {colors.border}"
    rounded: "{rounded.lg}"
    padding: "24px"
    display: "flex"
    justifyContent: "center"
    alignItems: "center"
  badge-status:
    rounded: "{rounded.full}"
    padding: "4px 12px"
---

## Overview
Spesifikasi ini mendefinisikan sistem desain aplikasi mobile "E-Learning Kampus". Mengusung gaya *Minimalist iOS* dengan sentuhan *Editorial*, desain ini berfokus pada ruang bernapas (*whitespace*) yang lega, hierarki informasi yang jelas, dan satu warna aksen utama (hijau *mint*) untuk memandu tindakan mahasiswa tanpa membuat layar terlihat penuh.

## Colors & Theming
Warna menggunakan sistem token semantik berbasis fungsi:
- **Primary (`#56C596`):** Dikhususkan HANYA untuk tombol aksi (CTA) utama, indikator *tab* aktif, dan highlight fokus (misalnya ring saat mengetik). Tidak untuk background luas.
- **Surface vs Background:** Elevasi dicapai melalui kontras tonal. Area kanvas utama menggunakan murni `#FFFFFF`, sementara *card* dan *input field* menggunakan `#F3F4F6`.
- **Status Semantic:** Merah untuk "Belum Dikumpulkan", Hijau untuk "Selesai/Terkumpul", Kuning untuk "Terlambat". Selalu gunakan versi pastel untuk *background badge* dan versi pekat untuk teksnya demi standar kontras.

## Typography
- Menggunakan **Inter** untuk keterbacaan tinggi di layar kecil.
- Gunakan fitur **Tabular Figures (`tnum`)** pada semua angka yang menunjukkan statistik, metrik, atau *progress* di *bento card* agar lebarnya sejajar.
- Spasi antar baris (*Line-height*) menggunakan rasio 1.5 - 1.6 pada *body* untuk menyesuaikan dengan ritme grid vertikal 8px.

## Spacing & Layout
Desain mengikuti sistem **Grid 8px** yang ketat (`Base unit = 4px`).
- Margin standar layar (kiri-kanan) selalu `{spacing.2xl}` (24px).
- Jarak antar kartu materi selalu `{spacing.lg}` (16px).
- Terapkan *Law of Proximity* (Gestalt): Jarak di atas *heading section* harus lebih besar (misal 32px) dibandingkan jarak di bawah *heading* menuju konten (misal 8px-16px).

## Shapes & Radius
- *Radius* mengikuti proporsi elemen: Tombol input dan teks menggunakan `{rounded.sm}` (8px) untuk kesan profesional, *card* menggunakan `{rounded.md}` (12px), dan *Badge/Tag/CTA Button* menggunakan `{rounded.full}` untuk kesan *friendly* dan mudah ditekan.
- Rumus radius *nested* yang digunakan: `r_inner = r_outer - padding`. (Contoh: jika *card* luar radius 16px dan *padding* 8px, elemen di dalamnya harus beradius 8px).

## Elevation & Depth
- **Flat Dominant:** Hindari penggunaan *drop shadow* tebal. Pisahkan elemen dengan garis tipis (`#E5E7EB`) atau perbedaan warna kanvas (Putih vs Light Gray).
- Pengecualian pada **Tombol Back Overlay**: Karena berada di atas gambar *banner* kursus (di *Course Detail*), tombol *back* berbentuk lingkaran wajib diberi bayangan halus (`0 4px 12px rgba(0,0,0,0.1)`) agar tidak menyatu dengan foto latar.

## Components Rules
1. **Course Header (Detail):** Gambar *banner* mata kuliah harus *full-bleed* menembus atas layar (*ignore safe-area padding* di atas) untuk kesan *immersive iOS*.
2. **Weekly Card Simple:** Area kartu minggu di daftar utama tidak memiliki tombol aksi. Sebaliknya, gunakan ikon *chevron-right* di sisi kanan untuk mengindikasikan bahwa seluruh blok kartu tersebut *tappable* (bisa ditekan).
3. **Pengumpulan Tugas (Form):**
   - **Textarea:** Wajib memiliki `min-height` setidaknya 100px agar pengguna mengerti mereka dapat mengetik jawaban yang panjang.
   - **Dropzone:** Area unggah *file* harus menonjol secara visual menggunakan batas putus-putus (*dashed border*) dan menyertakan instruksi batasan berkas secara jelas (contoh: "Maksimal 15MB").

## Rules to Never Break
- **JANGAN** gunakan gradien kompleks bergaya Y2K atau *shadow* tebal gaya Neubrutalism.
- **SELALU** cek rasio kontras teks (WCAG AA). Pastikan teks pada *background* abu-abu muda memiliki rasio di atas 4.5:1.
- **SELALU** pastikan area sentuh (*touch target*) untuk *mobile* minimal berukuran 44x44px, terutama untuk ikon navigasi (tombol *back*, ikon unduh).