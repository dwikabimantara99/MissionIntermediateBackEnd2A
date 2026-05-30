# Mission 2 - Edu Course API

Backend REST API sederhana untuk tugas Mission 2. Project ini melanjutkan database Edu Course dari Mission Intermediate Backend 1A, lalu menghubungkannya ke Node.js, Express, MySQL, dan Postman.

## Fitur

- Koneksi Node.js ke MySQL menggunakan `mysql2` dan `dotenv`.
- Query DML untuk tabel `courses`: `SELECT`, `INSERT`, `UPDATE`, dan `DELETE`.
- REST API sesuai instruksi tugas: `GET`, `POST`, `PATCH`, dan `DELETE`.
- Response JSON dengan status code yang jelas.
- Postman collection untuk uji endpoint.
- Laporan pengumpulan tersedia di [deliverables/Mission_2_Report.md](deliverables/Mission_2_Report.md).
- Ringkasan hasil test Postman tersedia di [deliverables/Postman_Test_Result.md](deliverables/Postman_Test_Result.md).

## Struktur Folder

```text
.
├── database/
│   └── schema.sql
├── postman/
│   └── EduCourse.postman_collection.json
├── src/
│   ├── config/
│   │   └── database.js
│   ├── middlewares/
│   │   └── error.middleware.js
│   ├── routes/
│   │   └── course.routes.js
│   ├── services/
│   │   └── course.service.js
│   ├── app.js
│   └── server.js
├── .env.example
├── package.json
└── README.md
```

## Persiapan

1. Pastikan Node.js dan npm sudah terinstall.
2. Pastikan MySQL berjalan. Jika command `mysql` tidak dikenali di terminal, import schema bisa tetap dilakukan lewat MySQL Workbench.
3. Buat file `.env` berdasarkan `.env.example`, lalu sesuaikan konfigurasi database.

Contoh:

```env
APP_PORT=3000
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=password_mysql_kamu
DB_NAME=educourse_db
```

## Setup Database

Import file [database/schema.sql](database/schema.sql) ke MySQL.

Jika menggunakan MySQL Workbench:

1. Buka MySQL Workbench.
2. Login ke koneksi MySQL lokal.
3. Buka file [database/schema.sql](database/schema.sql).
4. Jalankan seluruh script.

Script tersebut akan membuat database `educourse_db`, tabel dari ERD Mission 1A, dan beberapa data awal untuk `users`, `tutors`, `categories`, `courses`, serta `payment_methods`.

## Menjalankan Project

Install dependency:

```bash
npm install
```

Jika MySQL belum berjalan setelah laptop direstart, jalankan:

```bash
npm run mysql:start
```

Jalankan mode development:

```bash
npm run dev
```

Atau mode normal:

```bash
npm start
```

Jika berhasil, server berjalan di:

```text
http://localhost:3000
```

Untuk menghentikan MySQL lokal project ini:

```bash
npm run mysql:stop
```

## Verifikasi Otomatis

Saat MySQL dan API sudah berjalan, jalankan:

```bash
npm run test:api
```

Script ini melakukan alur pengujian `GET`, `POST`, `PATCH`, dan `DELETE` tanpa menghapus data seed utama.

## Endpoint

| Endpoint | Method | Keterangan |
| --- | --- | --- |
| `/course` | `GET` | Menampilkan semua course |
| `/course/:id` | `GET` | Menampilkan satu course berdasarkan id |
| `/course` | `POST` | Menambahkan course baru |
| `/course/:id` | `PATCH` | Mengubah course berdasarkan id |
| `/course/:id` | `DELETE` | Menghapus course berdasarkan id |

Endpoint `GET /course` juga mendukung filter ringan:

```text
/course?status=published
/course?level=beginner
/course?category_id=1
/course?search=node
```

## Contoh Body POST

```json
{
  "category_id": 1,
  "tutor_id": 1,
  "title": "Belajar API Testing dengan Postman",
  "slug": "belajar-api-testing-postman",
  "description": "Kelas praktik membuat dan menguji REST API.",
  "price": 99000,
  "level": "beginner",
  "thumbnail_url": "https://example.com/images/postman-api.jpg",
  "status": "published"
}
```

## Contoh Body PATCH

```json
{
  "title": "Belajar API Testing dengan Postman Updated",
  "price": 129000,
  "status": "published"
}
```

## Testing Dengan Postman

Import collection:

[postman/EduCourse.postman_collection.json](postman/EduCourse.postman_collection.json)

Collection tersebut berisi request untuk:

- `GET /course`
- `GET /course/:id`
- `POST /course`
- `PATCH /course/:id`
- `DELETE /course/:id`

Pastikan variable `baseUrl` bernilai:

```text
http://localhost:3000
```

## Catatan

- REST API menggunakan method `POST` untuk menambah data. Di slide tertulis method `INSERT`, tetapi `INSERT` adalah perintah SQL, bukan HTTP method.
- Jika muncul error duplicate slug, ubah nilai `slug` agar unik.
- Jika muncul error referenced data not found, pastikan `category_id` dan `tutor_id` tersedia di database.
