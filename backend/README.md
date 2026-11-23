# StudySpot Backend (Node.js + Express + Prisma ORM + Supabase)

Backend REST API untuk aplikasi **StudySpot Mobile** yang terhubung ke PostgreSQL Supabase, dibangun dengan arsitektur modular sesuai standar **/clean-code** (berkas < 150 baris, fungsi < 25 baris, *Single Responsibility Principle*).

---

## 1. Persyaratan Lingkungan
- Node.js >= 18.x (Direkomendasikan v20.x atau v24.x)
- Akun Supabase dengan PostgreSQL aktif

---

## 2. Struktur Direktori Modular (`backend/`)
```text
backend/
├── prisma/
│   ├── schema.prisma           # Skema 4 tabel relasional (users, spots, reviews, crowd_reports)
│   └── seed.js                 # Seeding 3 akun mahasiswa & 98 ruang nugas riil DIY
├── data/
│   ├── spots_scraped.csv       # Dataset mentah scraping ngopi-ngopi (98 kafe & workspace)
│   ├── spots_dataset.json      # Dataset terstruktur & terstandarisasi untuk seeding
│   └── process_dataset.py      # Script pemroses data mentah ke JSON
├── src/
│   ├── config/
│   │   └── prisma.js           # Singleton PrismaClient (< 15 baris)
│   ├── controllers/
│   │   ├── auth.controller.js  # HTTP controller autentikasi & profil (< 105 baris)
│   │   └── spot.controller.js  # HTTP controller katalog & ulasan spot (< 85 baris)
│   ├── services/
│   │   ├── auth.service.js     # Logika bisnis autentikasi, OTP, & JWT (< 150 baris)
│   │   ├── spot.service.js     # Logika bisnis database tempat nugas (< 115 baris)
│   │   └── mailer.service.js   # Layanan pengiriman email OTP (< 75 baris)
│   ├── middlewares/
│   │   ├── auth.middleware.js  # Verifikasi JWT bearer token (< 20 baris)
│   │   └── error.middleware.js # Penanganan route 404 & 500 (< 20 baris)
│   ├── utils/
│   │   ├── response.util.js    # Standard JSON response helper (< 20 baris)
│   │   └── spot.formatter.js   # Formatter agregasi rating & kapasitas (< 50 baris)
│   ├── routes/
│   │   ├── api.routes.js       # Aggregator routes & health check (< 15 baris)
│   │   ├── auth.routes.js      # Endpoint autentikasi (< 15 baris)
│   │   └── spot.routes.js      # Endpoint katalog spot (< 15 baris)
│   └── server.js               # Konfigurasi middleware & server Express (< 35 baris)
├── .env.example                # Template konfigurasi environment Supabase
├── .gitignore                  # Mengabaikan node_modules & file sensitif
├── package.json                # Dependensi & script eksekusi
├── server.js                   # Entry point server root (< 10 baris)
└── README.md                   # Dokumentasi lengkap
```

---

## 3. Langkah Instalasi & Menjalankan Server

### Langkah 1: Masuk ke folder backend & instal dependensi
```bash
cd backend
npm install
```

### Langkah 2: Konfigurasi Supabase `.env`
Buka file `backend/.env` (atau salin dari `.env.example` jika belum ada):
```bash
cp .env.example .env
```
Isi variabel dengan kredensial database Supabase Anda:
- **DATABASE_URL** (Mode *Transaction Pooler* port 6543):
  ```env
  DATABASE_URL="postgresql://postgres.[PROJECT-REF]:[YOUR-PASSWORD]@aws-0-[REGION].pooler.supabase.com:6543/postgres?pgbouncer=true"
  ```
- **DIRECT_URL** (Mode *Direct Connection* port 5432):
  ```env
  DIRECT_URL="postgresql://postgres.[PROJECT-REF]:[YOUR-PASSWORD]@aws-0-[REGION].pooler.supabase.com:5432/postgres"
  ```

### Langkah 3: Sinkronisasi Skema Database ke Supabase
```bash
npx prisma db push
```

### Langkah 4: Seeding 98 Tempat Nugas & Akun Mahasiswa
```bash
npm run prisma:seed
```

### Langkah 5: Jalankan Server Development
```bash
npm run dev
# atau: npm start
```
Server aktif di: `http://localhost:3000`.

---

## 4. Akun Bawaan (Default Credentials)
Password untuk semua akun bawaan: `password123`
1. `rafii` — Rafi'i Maulana (NIM: `124240138`, Prodi: `Sistem Informasi`)
2. `juan` — Juan Titisan (NIM: `124240147`, Prodi: `Sistem Informasi`)
3. `budi123` — Budi Doremi (NIM: `124240001`, Prodi: `Informatika`)

---

## 5. Ringkasan Endpoint REST API

| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/` | Root status server & health |
| `POST` | `/api/auth/register` | Pendaftaran akun mahasiswa baru |
| `POST` | `/api/auth/verify-otp` | Verifikasi kode OTP 6-digit |
| `POST` | `/api/auth/resend-otp` | Mengirim ulang kode OTP |
| `POST` | `/api/auth/login` | Login akun mahasiswa (menghasilkan JWT) |
| `GET` | `/api/auth/profile/:id` | Detail profil pengguna (butuh Bearer token) |
| `PUT` | `/api/auth/profile/:id` | Update nama, prodi, username, password (Bearer token) |
| `POST` | `/api/auth/forgot-password` | Permintaan OTP pemulihan sandi |
| `POST` | `/api/auth/reset-password` | Reset kata sandi dengan kode OTP |
| `GET` | `/api/spots` | Ambil 98 tempat nugas (mendukung `?category=` dan `?search=`) |
| `GET` | `/api/spots/:id` | Detail lengkap tempat nugas, fasilitas, & ulasan |
| `POST` | `/api/spots` | Tambah tempat nugas baru ke katalog |
| `PATCH`| `/api/spots/:id/crowd` | Perbarui status keramaian & kecepatan Wi-Fi |
| `POST` | `/api/spots/:id/reviews` | Kirim ulasan dan rating tempat nugas |
