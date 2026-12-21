# ADR-003: Statistik lalu lintas lewat proksi Cloudflare

- **Status:** Accepted (permintaan pemilik, 2026-12-21)
- **Tanggal:** 2026-12-21
- **Mengubah sebagian:** ADR-001 butir 6 (tanpa cookie, formulir, atau analitik).

## Konteks

Hosting tetap GitHub Pages di `tanukonomy.app`, DNS di Cloudflare. GitHub
Pages tidak menyediakan log atau statistik lalu lintas situs. Pemilik ingin
melihat jumlah pengunjung mentah. Kebijakan privasi menjanjikan tanpa
cookie dan tanpa analitik, jadi cara yang dipilih tidak boleh menambah kode
ke halaman.

## Keputusan

1. **Record A `tanukonomy.app` dibuat Proxied** (awan oranye) dan SSL/TLS
   disetel **Full**. Statistik dibaca di Cloudflare → Analytics & Logs →
   Traffic. Dihitung di server Cloudflare: tanpa JavaScript klien, tanpa
   cookie dari situs.
2. **Tidak dipakai, dan harus tetap mati**, karena menyuntikkan skrip atau
   memasang cookie:
   - Web Analytics (beacon JavaScript)
   - Scrape Shield → Email Address Obfuscation (footer memuat `halo@`)
   - Speed → Rocket Loader
   - Security → Bot Fight Mode (memasang cookie `__cf_bm`)
3. **Kebijakan privasi bagian 8** (id, en) menyebut GitHub Pages dan
   Cloudflare sebagai pemroses permintaan, dan statistik agregat itu.
   `LEGAL_EFFECTIVE_DATE` menjadi 2026-12-21.
4. Atribusi install tetap lewat parameter `referrer=utm_*` ke Google Play
   (tidak ada pelacak di situs).

## Pemeriksaan setelah proksi dinyalakan

```sh
curl -sI https://tanukonomy.app/ | grep -i "set-cookie"        # harus kosong
curl -s  https://tanukonomy.app/ | grep -o '<script[^>]*>' | sort | uniq -c
# hanya boleh: <script type="application/ld+json">
curl -s  https://tanukonomy.app/ | grep -i "cloudflareinsights\|email-decode\|rocket"  # harus kosong
```

Ulangi pemeriksaan ini setiap kali mengubah setelan zona Cloudflare.

## Konsekuensi

- Cloudflare ikut memproses alamat IP dan data teknis permintaan
  (termasuk TLS yang diakhiri di Cloudflare).
- Angka pengunjung ikut menghitung bot, dan rincian per halaman dan per
  referrer terbatas di paket gratis.
- HTML tidak di-cache Cloudflare secara bawaan, jadi hasil deploy GitHub
  Pages langsung terlihat. Kalau aturan cache ditambah, bersihkan cache
  setelah deploy.
- Pembuatan ulang sertifikat GitHub Pages tetap berjalan lewat proksi;
  kalau HTTPS bermasalah, matikan proksi sementara (awan abu-abu).
- Menambah analitik berbasis JavaScript tetap butuh ADR baru.
