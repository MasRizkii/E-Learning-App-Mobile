-- ==============================================================================
-- UNWAHAS E-LEARNING KAMPUS: Database Schema for Submissions and Course Materials
-- File: supabase/migrations/20261105_submissions_and_materials.sql
-- ==============================================================================

-- 1. Table: submissions (Menampung pengumpulan tugas mahasiswa & penilaian dosen)
CREATE TABLE IF NOT EXISTS public.submissions (
    id TEXT PRIMARY KEY,
    material_id TEXT NOT NULL DEFAULT '',
    student_id TEXT NOT NULL DEFAULT '',
    student_name TEXT NOT NULL DEFAULT 'Mahasiswa UNWAHAS',
    student_nim TEXT NOT NULL DEFAULT '220101000',
    student_avatar TEXT,
    text_content TEXT,
    file_url TEXT NOT NULL,
    file_name TEXT NOT NULL DEFAULT 'Tugas_Mahasiswa.pdf',
    file_size TEXT NOT NULL DEFAULT '2.4 MB',
    course_code TEXT NOT NULL DEFAULT 'TIK2610W',
    course_title TEXT NOT NULL DEFAULT 'Metode Numerik',
    week_label TEXT NOT NULL DEFAULT 'Minggu 2 • Tugas Mandiri',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    grade NUMERIC(5, 2),
    feedback TEXT,
    graded_at TIMESTAMPTZ
);

-- Indexing for fast queries by course, student, and grading status
CREATE INDEX IF NOT EXISTS idx_submissions_course_code ON public.submissions(course_code);
CREATE INDEX IF NOT EXISTS idx_submissions_student_id ON public.submissions(student_id);
CREATE INDEX IF NOT EXISTS idx_submissions_graded ON public.submissions(grade);
CREATE INDEX IF NOT EXISTS idx_submissions_created_at ON public.submissions(created_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;

-- Allow public/authenticated read and write access for e-learning users
CREATE POLICY "Allow public read access to submissions"
ON public.submissions FOR SELECT
USING (true);

CREATE POLICY "Allow public insert to submissions"
ON public.submissions FOR INSERT
WITH CHECK (true);

CREATE POLICY "Allow public update to submissions"
ON public.submissions FOR UPDATE
USING (true);

-- Enable Realtime replication on submissions table
ALTER PUBLICATION supabase_realtime ADD TABLE public.submissions;


-- 2. Table: course_materials (Menampung silabus dan materi perkuliahan realtime)
CREATE TABLE IF NOT EXISTS public.course_materials (
    id TEXT PRIMARY KEY,
    course_code TEXT NOT NULL,
    course_title TEXT NOT NULL,
    week_number INT NOT NULL,
    date TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    status TEXT NOT NULL DEFAULT 'locked',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexing for course materials
CREATE INDEX IF NOT EXISTS idx_materials_course_code ON public.course_materials(course_code);
CREATE INDEX IF NOT EXISTS idx_materials_week_number ON public.course_materials(week_number);

-- Enable Row Level Security (RLS)
ALTER TABLE public.course_materials ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read access to course_materials"
ON public.course_materials FOR SELECT
USING (true);

CREATE POLICY "Allow public insert/update to course_materials"
ON public.course_materials FOR ALL
USING (true);

-- Enable Realtime replication on course_materials table
ALTER PUBLICATION supabase_realtime ADD TABLE public.course_materials;


-- 3. Initial Seed Data (Contoh Data Tugas yang Telah Terkumpul)
INSERT INTO public.submissions (
    id, material_id, student_id, student_name, student_nim, student_avatar,
    text_content, file_url, file_name, file_size, course_code, course_title,
    week_label, created_at, grade, feedback, graded_at
) VALUES 
(
    'sub_001', 'mat_002', 'std_001', 'Arya Pratama', '220101019',
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100&auto=format&fit=crop&q=80',
    'Berikut terlampir laporan praktikum algoritma Biseksi dan Regula Falsi dengan pengujian 5 fungsi polinomial.',
    'https://storage.googleapis.com/elearning-unwahas/submissions/Laporan_Metode_Numerik_Arya.pdf',
    'Laporan_Metode_Numerik_Arya.pdf', '3.2 MB', 'TIK2610W', 'Metode Numerik',
    'Minggu 2 • Akar Persamaan Non-Linear', NOW() - INTERVAL '2 hours',
    NULL, NULL, NULL
),
(
    'sub_002', 'mat_002', 'std_002', 'Nabila Zahra', '220101045',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&auto=format&fit=crop&q=80',
    'Tugas evaluasi konvergensi akar persamaan. Telah menyertakan grafik komparasi iterasi.',
    'https://storage.googleapis.com/elearning-unwahas/submissions/Tugas2_NabilaZahra.pdf',
    'Tugas2_NabilaZahra.pdf', '1.9 MB', 'TIK2610W', 'Metode Numerik',
    'Minggu 2 • Akar Persamaan Non-Linear', NOW() - INTERVAL '5 hours',
    92, 'Analisis galat sangat detail dan grafik konvergensi sangat rapi. Pertahankan!', NOW() - INTERVAL '1 hour'
),
(
    'sub_003', 'mat_001', 'std_003', 'Rifqi Ramadhan', '220101032',
    'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=100&auto=format&fit=crop&q=80',
    'Laporan implementasi pencarian A* pada graf peta kampus UNWAHAS.',
    'https://storage.googleapis.com/elearning-unwahas/submissions/Tugas_AI_Rifqi.pdf',
    'Tugas_AI_Rifqi.pdf', '4.1 MB', 'TIK3102W', 'Kecerdasan Buatan',
    'Minggu 2 • Algoritma Pencarian Heuristik & A*', NOW() - INTERVAL '1 day',
    88, 'Heuristik Manhattan distance sudah tepat. Kode Python terstruktur.', NOW() - INTERVAL '12 hours'
)
ON CONFLICT (id) DO NOTHING;
