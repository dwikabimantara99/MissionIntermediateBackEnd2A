# Postman Collection Test Result

Tanggal testing: 30 Mei 2026

Collection:

```text
postman/EduCourse.postman_collection.json
```

Base URL:

```text
http://localhost:3000
```

Runner:

```text
Newman - Postman Collection Runner
```

## Ringkasan Hasil

| Item | Executed | Failed |
| --- | ---: | ---: |
| Iterations | 1 | 0 |
| Requests | 6 | 0 |
| Test Scripts | 6 | 0 |
| Assertions | 12 | 0 |

Hasil akhir:

```text
All Postman collection tests passed.
```

## Detail Request Yang Diuji

| No | Request | Method | Status | Hasil |
| --- | --- | --- | --- | --- |
| 1 | `/` | `GET` | `200 OK` | Berhasil |
| 2 | `/course` | `GET` | `200 OK` | Berhasil |
| 3 | `/course/1` | `GET` | `200 OK` | Berhasil |
| 4 | `/course` | `POST` | `201 Created` | Berhasil |
| 5 | `/course/:id` | `PATCH` | `200 OK` | Berhasil |
| 6 | `/course/:id` | `DELETE` | `200 OK` | Berhasil |

## Assertions Yang Lolos

- Health check mengembalikan status `200`.
- API mengembalikan pesan `Edu Course API is running`.
- `GET /course` mengembalikan data berbentuk array.
- `GET /course/1` mengembalikan satu data course.
- `POST /course` berhasil membuat course baru.
- `PATCH /course/:id` berhasil mengubah harga course menjadi `129000`.
- `DELETE /course/:id` berhasil menghapus course yang dibuat saat testing.

## Catatan

Request `POST`, `PATCH`, dan `DELETE` menggunakan data sementara dari Postman collection. Setelah test selesai, course sementara tersebut sudah dihapus kembali sehingga data seed utama tetap rapi.
