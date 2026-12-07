# Undangan Digital

Website undangan pernikahan statis yang menggunakan React runtime lokal dan
Supabase untuk RSVP serta ucapan dan doa.

## Menyiapkan Supabase

1. Buat proyek Supabase.
2. Buka **SQL Editor**, lalu jalankan seluruh isi `supabase/schema.sql`.
3. Pada `index.html`, ganti `YOUR_SUPABASE_URL` dan
   `YOUR_SUPABASE_ANON_KEY` di metode `getSupabaseClient()` dengan URL proyek
   dan publishable/anon key milik proyek tersebut.
4. Jangan menaruh `service_role` key di halaman web. RSVP disimpan melalui
   fungsi RPC; data RSVP privat, sedangkan daftar ucapan hanya menampilkan nama
   dan pesan.

Fungsi database `submit_wedding_rsvp` menyimpan RSVP dan, jika diisi, ucapan
dalam satu transaksi. Fungsi `get_public_wishes` hanya mengembalikan ucapan
publik terbaru (maksimal 100). Akses langsung ke tabel ditutup untuk peran
publik.

## Menjalankan

Sajikan folder ini melalui server HTTP statis, lalu buka `index.html`.
Contohnya, jika Python tersedia:

```powershell
python -m http.server 8000
```

Buka `http://localhost:8000`. Supabase JavaScript client dan Google Fonts
memerlukan koneksi internet.

## Nama tamu pada sampul

Tambahkan parameter `to` pada URL undangan. Spasi dapat ditulis sebagai `+`;
nama akan ditampilkan dengan huruf awal setiap kata kapital. Contoh:

```text
http://localhost:8000/index.html?to=Asdar+dan+Pasangan
```

Parameter `nama` juga didukung. Jika parameter kosong atau tidak disertakan,
nilai dari `to` juga otomatis mengisi kolom nama pada formulir RSVP dan tetap
bisa diedit. Jika tidak ada nama di URL, sampul menampilkan `Tamu Undangan`
dan kolom nama RSVP tetap kosong.

Pada formulir RSVP, tombol **Buat doa** mengisi area ucapan dengan salah satu
dari 10 template yang dapat diedit sebelum dikirim.

# undangan-desember
