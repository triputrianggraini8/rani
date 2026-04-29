-- ============================================
-- MenuAyam - Supabase Database Schema
-- Jalankan SQL ini di Supabase SQL Editor
-- ============================================

-- Tabel Menu (Resep Ayam)
CREATE TABLE IF NOT EXISTS menu (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    nama TEXT NOT NULL,
    deskripsi TEXT,
    waktu_masak INTEGER DEFAULT 30, -- menit
    porsi INTEGER DEFAULT 2,
    tingkat_kesulitan TEXT DEFAULT 'Mudah' CHECK (tingkat_kesulitan IN ('Mudah', 'Sedang', 'Sulit')),
    gambar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabel Bahan
CREATE TABLE IF NOT EXISTS bahan (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    nama TEXT NOT NULL UNIQUE,
    satuan TEXT DEFAULT 'gram',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabel Relasi Menu-Bahan
CREATE TABLE IF NOT EXISTS menu_bahan (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    menu_id UUID REFERENCES menu(id) ON DELETE CASCADE,
    bahan_id UUID REFERENCES bahan(id) ON DELETE CASCADE,
    jumlah NUMERIC DEFAULT 0,
    keterangan TEXT,
    UNIQUE(menu_id, bahan_id)
);

-- Tabel Langkah Memasak
CREATE TABLE IF NOT EXISTS langkah_memasak (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    menu_id UUID REFERENCES menu(id) ON DELETE CASCADE,
    urutan INTEGER NOT NULL,
    instruksi TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- SEED DATA - Menu Ayam
-- ============================================

-- Insert Bahan-bahan dasar
INSERT INTO bahan (nama, satuan) VALUES
    ('Ayam', 'gram'),
    ('Bawang Merah', 'siung'),
    ('Bawang Putih', 'siung'),
    ('Cabai Merah', 'buah'),
    ('Cabai Rawit', 'buah'),
    ('Kemiri', 'butir'),
    ('Kunyit', 'gram'),
    ('Jahe', 'gram'),
    ('Lengkuas', 'gram'),
    ('Serai', 'batang'),
    ('Daun Salam', 'lembar'),
    ('Daun Jeruk', 'lembar'),
    ('Santan', 'ml'),
    ('Kecap Manis', 'sdm'),
    ('Garam', 'sdt'),
    ('Merica', 'sdt'),
    ('Minyak Goreng', 'sdm'),
    ('Air', 'ml'),
    ('Tepung Terigu', 'gram'),
    ('Telur', 'butir'),
    ('Ketumbar', 'sdt'),
    ('Gula Merah', 'gram'),
    ('Tomat', 'buah'),
    ('Daun Bawang', 'batang'),
    ('Jeruk Nipis', 'buah')
ON CONFLICT (nama) DO NOTHING;

-- Insert Menu
WITH inserted_menu AS (
    INSERT INTO menu (nama, deskripsi, waktu_masak, porsi, tingkat_kesulitan) VALUES
    ('Ayam Goreng Kremes', 'Ayam goreng renyah dengan kremesan gurih yang menggugah selera', 45, 4, 'Sedang'),
    ('Ayam Bakar Kecap', 'Ayam bakar manis gurih dengan bumbu kecap yang meresap sempurna', 60, 4, 'Mudah'),
    ('Opor Ayam', 'Ayam berkuah santan kuning yang kaya rempah, hidangan istimewa', 75, 6, 'Sedang'),
    ('Ayam Geprek', 'Ayam goreng crispy yang dipres dengan sambal bawang pedas menyengat', 40, 2, 'Mudah'),
    ('Soto Ayam', 'Sup ayam bening segar dengan rempah pilihan dan pelengkap lezat', 90, 6, 'Sedang'),
    ('Ayam Rica-Rica', 'Ayam pedas khas Manado dengan cabai berlimpah yang menggugah selera', 50, 4, 'Mudah'),
    ('Gulai Ayam', 'Ayam berkuah santan kental dengan bumbu rempah gulai yang harum', 80, 6, 'Sulit'),
    ('Ayam Penyet', 'Ayam goreng yang dipenyet dengan sambal terasi pedas tradisional', 45, 2, 'Mudah')
    RETURNING id, nama
)
SELECT * FROM inserted_menu;

-- ============================================
-- Insert Menu-Bahan Relations
-- ============================================

-- Ayam Goreng Kremes
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 500
        WHEN 'Bawang Putih' THEN 5
        WHEN 'Bawang Merah' THEN 4
        WHEN 'Ketumbar' THEN 1
        WHEN 'Kunyit' THEN 5
        WHEN 'Garam' THEN 1
        WHEN 'Tepung Terigu' THEN 3
        WHEN 'Minyak Goreng' THEN 500
        WHEN 'Air' THEN 200
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Ayam Goreng Kremes'
AND b.nama IN ('Ayam','Bawang Putih','Bawang Merah','Ketumbar','Kunyit','Garam','Tepung Terigu','Minyak Goreng','Air');

-- Ayam Bakar Kecap
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 600
        WHEN 'Kecap Manis' THEN 4
        WHEN 'Bawang Putih' THEN 4
        WHEN 'Bawang Merah' THEN 3
        WHEN 'Jahe' THEN 10
        WHEN 'Kunyit' THEN 5
        WHEN 'Garam' THEN 1
        WHEN 'Merica' THEN 0.5
        WHEN 'Minyak Goreng' THEN 2
        WHEN 'Jeruk Nipis' THEN 1
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Ayam Bakar Kecap'
AND b.nama IN ('Ayam','Kecap Manis','Bawang Putih','Bawang Merah','Jahe','Kunyit','Garam','Merica','Minyak Goreng','Jeruk Nipis');

-- Opor Ayam
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 700
        WHEN 'Santan' THEN 400
        WHEN 'Bawang Merah' THEN 6
        WHEN 'Bawang Putih' THEN 4
        WHEN 'Kemiri' THEN 4
        WHEN 'Ketumbar' THEN 1
        WHEN 'Kunyit' THEN 5
        WHEN 'Lengkuas' THEN 15
        WHEN 'Serai' THEN 2
        WHEN 'Daun Salam' THEN 3
        WHEN 'Daun Jeruk' THEN 4
        WHEN 'Garam' THEN 1
        WHEN 'Gula Merah' THEN 10
        WHEN 'Minyak Goreng' THEN 3
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Opor Ayam'
AND b.nama IN ('Ayam','Santan','Bawang Merah','Bawang Putih','Kemiri','Ketumbar','Kunyit','Lengkuas','Serai','Daun Salam','Daun Jeruk','Garam','Gula Merah','Minyak Goreng');

-- Ayam Geprek
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 400
        WHEN 'Tepung Terigu' THEN 150
        WHEN 'Telur' THEN 1
        WHEN 'Bawang Putih' THEN 5
        WHEN 'Cabai Rawit' THEN 15
        WHEN 'Cabai Merah' THEN 3
        WHEN 'Garam' THEN 1
        WHEN 'Minyak Goreng' THEN 300
        WHEN 'Jeruk Nipis' THEN 1
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Ayam Geprek'
AND b.nama IN ('Ayam','Tepung Terigu','Telur','Bawang Putih','Cabai Rawit','Cabai Merah','Garam','Minyak Goreng','Jeruk Nipis');

-- Soto Ayam
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 500
        WHEN 'Bawang Merah' THEN 6
        WHEN 'Bawang Putih' THEN 4
        WHEN 'Kunyit' THEN 10
        WHEN 'Jahe' THEN 15
        WHEN 'Lengkuas' THEN 10
        WHEN 'Serai' THEN 2
        WHEN 'Daun Salam' THEN 3
        WHEN 'Daun Jeruk' THEN 3
        WHEN 'Daun Bawang' THEN 2
        WHEN 'Garam' THEN 1
        WHEN 'Merica' THEN 0.5
        WHEN 'Air' THEN 1500
        WHEN 'Minyak Goreng' THEN 2
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Soto Ayam'
AND b.nama IN ('Ayam','Bawang Merah','Bawang Putih','Kunyit','Jahe','Lengkuas','Serai','Daun Salam','Daun Jeruk','Daun Bawang','Garam','Merica','Air','Minyak Goreng');

-- Ayam Rica-Rica
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 500
        WHEN 'Cabai Merah' THEN 8
        WHEN 'Cabai Rawit' THEN 10
        WHEN 'Bawang Merah' THEN 5
        WHEN 'Bawang Putih' THEN 4
        WHEN 'Jahe' THEN 15
        WHEN 'Serai' THEN 2
        WHEN 'Daun Jeruk' THEN 4
        WHEN 'Tomat' THEN 2
        WHEN 'Garam' THEN 1
        WHEN 'Gula Merah' THEN 10
        WHEN 'Minyak Goreng' THEN 3
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Ayam Rica-Rica'
AND b.nama IN ('Ayam','Cabai Merah','Cabai Rawit','Bawang Merah','Bawang Putih','Jahe','Serai','Daun Jeruk','Tomat','Garam','Gula Merah','Minyak Goreng');

-- Gulai Ayam
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 700
        WHEN 'Santan' THEN 500
        WHEN 'Cabai Merah' THEN 6
        WHEN 'Bawang Merah' THEN 7
        WHEN 'Bawang Putih' THEN 5
        WHEN 'Kemiri' THEN 5
        WHEN 'Kunyit' THEN 10
        WHEN 'Jahe' THEN 15
        WHEN 'Lengkuas' THEN 15
        WHEN 'Serai' THEN 2
        WHEN 'Daun Salam' THEN 3
        WHEN 'Daun Jeruk' THEN 4
        WHEN 'Ketumbar' THEN 1
        WHEN 'Garam' THEN 1
        WHEN 'Gula Merah' THEN 15
        WHEN 'Minyak Goreng' THEN 3
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Gulai Ayam'
AND b.nama IN ('Ayam','Santan','Cabai Merah','Bawang Merah','Bawang Putih','Kemiri','Kunyit','Jahe','Lengkuas','Serai','Daun Salam','Daun Jeruk','Ketumbar','Garam','Gula Merah','Minyak Goreng');

-- Ayam Penyet
INSERT INTO menu_bahan (menu_id, bahan_id, jumlah, keterangan)
SELECT m.id, b.id,
    CASE b.nama
        WHEN 'Ayam' THEN 400
        WHEN 'Bawang Putih' THEN 3
        WHEN 'Kunyit' THEN 5
        WHEN 'Ketumbar' THEN 0.5
        WHEN 'Cabai Rawit' THEN 10
        WHEN 'Cabai Merah' THEN 3
        WHEN 'Tomat' THEN 1
        WHEN 'Garam' THEN 1
        WHEN 'Minyak Goreng' THEN 300
        WHEN 'Jeruk Nipis' THEN 1
    END as jumlah,
    NULL as keterangan
FROM menu m, bahan b
WHERE m.nama = 'Ayam Penyet'
AND b.nama IN ('Ayam','Bawang Putih','Kunyit','Ketumbar','Cabai Rawit','Cabai Merah','Tomat','Garam','Minyak Goreng','Jeruk Nipis');

-- ============================================
-- Langkah Memasak
-- ============================================

-- Langkah Ayam Goreng Kremes
INSERT INTO langkah_memasak (menu_id, urutan, instruksi)
SELECT m.id, l.urutan, l.instruksi
FROM menu m,
(VALUES
    (1, 'Haluskan bawang putih, bawang merah, ketumbar, dan kunyit menjadi bumbu halus'),
    (2, 'Lumuri potongan ayam dengan bumbu halus, tambahkan garam, diamkan 30 menit agar meresap'),
    (3, 'Rebus ayam bersama bumbu hingga setengah matang, sisihkan air rebusan'),
    (4, 'Buat adonan kremes: campurkan tepung terigu dengan air rebusan ayam hingga encer'),
    (5, 'Goreng ayam dalam minyak panas hingga matang dan berwarna keemasan'),
    (6, 'Tuangkan adonan kremes ke minyak goreng, aduk-aduk hingga membentuk serpihan renyah'),
    (7, 'Sajikan ayam goreng dengan taburan kremes di atasnya')
) AS l(urutan, instruksi)
WHERE m.nama = 'Ayam Goreng Kremes';

-- Langkah Ayam Bakar Kecap
INSERT INTO langkah_memasak (menu_id, urutan, instruksi)
SELECT m.id, l.urutan, l.instruksi
FROM menu m,
(VALUES
    (1, 'Haluskan bawang putih, bawang merah, jahe, dan kunyit'),
    (2, 'Lumuri ayam dengan bumbu halus, kecap manis, garam, merica, dan perasan jeruk nipis'),
    (3, 'Diamkan minimal 1 jam agar bumbu meresap sempurna'),
    (4, 'Bakar ayam di atas bara api atau panggangan sambil bolak-balik'),
    (5, 'Olesi dengan sisa marinasi setiap 10 menit agar tidak kering'),
    (6, 'Bakar hingga matang dan sedikit kecokelatan'),
    (7, 'Sajikan dengan lalapan dan sambal')
) AS l(urutan, instruksi)
WHERE m.nama = 'Ayam Bakar Kecap';

-- Langkah Opor Ayam
INSERT INTO langkah_memasak (menu_id, urutan, instruksi)
SELECT m.id, l.urutan, l.instruksi
FROM menu m,
(VALUES
    (1, 'Haluskan bawang merah, bawang putih, kemiri, ketumbar, dan kunyit'),
    (2, 'Tumis bumbu halus hingga harum, masukkan serai, lengkuas, daun salam, dan daun jeruk'),
    (3, 'Masukkan potongan ayam, aduk hingga ayam berubah warna'),
    (4, 'Tuang santan encer, masak dengan api sedang sambil sesekali diaduk'),
    (5, 'Tambahkan garam dan gula merah, koreksi rasa'),
    (6, 'Masukkan santan kental, masak hingga kuah mengental dan ayam matang'),
    (7, 'Sajikan dengan lontong atau ketupat')
) AS l(urutan, instruksi)
WHERE m.nama = 'Opor Ayam';

-- Langkah Ayam Geprek
INSERT INTO langkah_memasak (menu_id, urutan, instruksi)
SELECT m.id, l.urutan, l.instruksi
FROM menu m,
(VALUES
    (1, 'Marinasi ayam dengan bawang putih halus, garam, dan perasan jeruk nipis selama 20 menit'),
    (2, 'Celupkan ayam ke dalam kocokan telur, lalu baluri dengan tepung terigu berbumbu'),
    (3, 'Goreng dalam minyak panas hingga crispy dan matang merata'),
    (4, 'Ulek sambal: haluskan cabai rawit, cabai merah, bawang putih, dan garam'),
    (5, 'Letakkan ayam goreng di atas cobek, uleg/geprek hingga pipih'),
    (6, 'Tuangkan sambal di atas ayam yang sudah digeprek'),
    (7, 'Sajikan dengan nasi hangat')
) AS l(urutan, instruksi)
WHERE m.nama = 'Ayam Geprek';

-- Enable RLS dan buat policy public
ALTER TABLE menu ENABLE ROW LEVEL SECURITY;
ALTER TABLE bahan ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_bahan ENABLE ROW LEVEL SECURITY;
ALTER TABLE langkah_memasak ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow all" ON menu FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all" ON bahan FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all" ON menu_bahan FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all" ON langkah_memasak FOR ALL USING (true) WITH CHECK (true);
