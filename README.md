# 🍗 MenuAyam
**Sistem Rekomendasi Olahan Ayam Berdasarkan Bahan Tersedia**

---

## 📦 Instalasi

### 1. Clone / download project ini

### 2. Install dependencies
```bash
pip install -r requirements.txt
```

### 3. Setup Supabase
1. Buat project baru di [supabase.com](https://supabase.com)
2. Buka **SQL Editor** di Supabase dashboard
3. Copy & paste seluruh isi `schema.sql` → **Run**
4. Data awal (8 menu + bahan-bahan) akan otomatis ter-insert

### 4. Konfigurasi `.env`
```bash
cp .env.example .env
```
Edit `.env` dengan kredensial Supabase kamu:
```
SUPABASE_URL=https://xxxxxxxxxxxx.supabase.co
SUPABASE_KEY=eyJhbGciOiJIUzI1NiIsInR...
FLASK_SECRET_KEY=ganti-dengan-random-string
```

**Cara dapat SUPABASE_URL & SUPABASE_KEY:**
- Masuk ke project Supabase → Settings → API
- Copy "Project URL" → `SUPABASE_URL`
- Copy "anon public" key → `SUPABASE_KEY`

### 5. Jalankan aplikasi
```bash
python app.py
```

Buka browser: **http://localhost:5000**

---

## 🗂️ Struktur Project
```
menuayam/
├── app.py              # Flask main app (routes & logic)
├── schema.sql          # Database schema + seed data
├── requirements.txt    # Python dependencies
├── .env.example        # Template environment variables
├── templates/
│   ├── base.html       # Base template (navbar, footer)
│   ├── index.html      # Halaman utama (rekomendasi)
│   ├── detail_menu.html
│   └── admin/
│       ├── menu_list.html
│       ├── menu_form.html  # Form tambah/edit menu
│       └── bahan_list.html
└── static/
    ├── css/style.css
    └── js/main.js
```

---

## 🔧 Fitur

| Fitur | Route |
|-------|-------|
| Rekomendasi menu berdasarkan bahan | `GET /` |
| Proses rekomendasi (AJAX) | `POST /rekomendasi` |
| Detail menu | `GET /menu/<id>` |
| List admin menu | `GET /admin/menu` |
| Tambah menu | `GET/POST /admin/menu/tambah` |
| Edit menu | `GET/POST /admin/menu/edit/<id>` |
| Hapus menu | `POST /admin/menu/hapus/<id>` |
| List admin bahan | `GET /admin/bahan` |
| Tambah bahan | `POST /admin/bahan/tambah` |
| Edit bahan | `POST /admin/bahan/edit/<id>` |
| Hapus bahan | `POST /admin/bahan/hapus/<id>` |

---

## 🧠 Cara Kerja Algoritma Rekomendasi

1. User memilih bahan yang dimiliki
2. Sistem mengambil semua menu dari database
3. Untuk setiap menu, dihitung:
   - **Bahan cocok** = bahan menu yang dimiliki user
   - **Persentase** = (bahan cocok / total bahan menu) × 100
4. Hasil diurutkan dari persentase tertinggi
5. Ditampilkan beserta info bahan yang kurang

---

## 🗄️ Struktur Database

| Tabel | Deskripsi |
|-------|-----------|
| `menu` | Data resep ayam |
| `bahan` | Master data bahan |
| `menu_bahan` | Relasi menu ↔ bahan (many-to-many) |
| `langkah_memasak` | Langkah memasak per menu |
