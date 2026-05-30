# Mission 2 - Edu Course API Testing Project

Tanggal pengerjaan: 30 Mei 2026

## Ringkasan

Project ini melanjutkan Mission Intermediate Backend 1A dengan membuat REST API sederhana untuk aplikasi Edu Course. Database dari mission sebelumnya dikonversi ke MySQL, lalu dihubungkan ke Node.js dan Express.js. Endpoint diuji menggunakan alur yang sama seperti Postman: `GET`, `POST`, `PATCH`, dan `DELETE`.

## Kesesuaian Dengan Instruksi PPT

| Instruksi PPT | Implementasi |
| --- | --- |
| Connecting to Database | Koneksi MySQL dibuat di `src/config/database.js` menggunakan `mysql2` dan konfigurasi `.env`. |
| Konfigurasi host, username, password, port, database name | File `.env` berisi `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, dan `DB_NAME`. |
| Service query `SELECT` semua data | Fungsi `getAllCourses()` di `src/services/course.service.js`. |
| Service query `SELECT` berdasarkan id | Fungsi `getCourseById()` di `src/services/course.service.js`. |
| Service query `INSERT` | Fungsi `createCourse()` di `src/services/course.service.js`. |
| Service query `UPDATE` berdasarkan id | Fungsi `updateCourse()` di `src/services/course.service.js`. |
| Service query `DELETE` berdasarkan id | Fungsi `deleteCourse()` di `src/services/course.service.js`. |
| REST API `GET` semua course | `GET /course` di `src/routes/course.routes.js`. |
| REST API `GET` satu course | `GET /course/:id` di `src/routes/course.routes.js`. |
| REST API tambah course | `POST /course` di `src/routes/course.routes.js`. |
| REST API ubah course | `PATCH /course/:id` di `src/routes/course.routes.js`. |
| REST API hapus course | `DELETE /course/:id` di `src/routes/course.routes.js`. |
| Testing dengan Postman | Collection tersedia di `postman/EduCourse.postman_collection.json`. |

## Endpoint

| Endpoint | Method | Keterangan |
| --- | --- | --- |
| `/course` | `GET` | Menampilkan semua course/kelas |
| `/course/:id` | `GET` | Menampilkan satu course/kelas berdasarkan id |
| `/course` | `POST` | Menambahkan data course/kelas |
| `/course/:id` | `PATCH` | Mengubah data course/kelas berdasarkan id |
| `/course/:id` | `DELETE` | Menghapus data course/kelas berdasarkan id |

## Database

Database menggunakan MySQL:

```text
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=educourse_db
```

File schema:

```text
database/schema.sql
```

Data seed awal yang tersedia:

| Tabel | Jumlah Data Awal |
| --- | --- |
| `users` | 4 |
| `tutors` | 2 |
| `categories` | 3 |
| `courses` | 3 |
| `payment_methods` | 11 |

## Hasil Testing

Testing otomatis dijalankan dengan:

```bash
npm run test:api
```

Hasil:

```text
All API checks passed
```

Postman collection juga sudah dijalankan menggunakan Newman, yaitu runner resmi untuk Postman collection.

Hasil:

```text
Requests: 6 executed, 0 failed
Assertions: 12 executed, 0 failed
```

Ringkasan hasil testing tersedia di:

```text
deliverables/Postman_Test_Result.md
```

Yang diuji:

- `GET /` mengembalikan status `200`.
- `GET /course` mengembalikan list course.
- `GET /course/1` mengembalikan detail course.
- `POST /course` berhasil menambahkan course sementara.
- `PATCH /course/:id` berhasil mengubah course sementara.
- `DELETE /course/:id` berhasil menghapus course sementara.
- `GET /course/:id` setelah delete mengembalikan `404`.

## Cara Menjalankan

1. Jalankan MySQL lokal:

```bash
npm run mysql:start
```

2. Jalankan API:

```bash
npm run dev
```

3. Buka Postman dan import:

```text
postman/EduCourse.postman_collection.json
```

4. Pastikan variable `baseUrl` di Postman:

```text
http://localhost:3000
```

## Catatan

Pada slide PPT tertulis method `INSERT`. Dalam REST API, method HTTP yang benar untuk menambahkan data adalah `POST`, sedangkan `INSERT` digunakan di sisi SQL query.
