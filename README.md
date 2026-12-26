# tanukonomy-web

Landing page, kebijakan privasi, syarat dan ketentuan, dan halaman
pemasangan dari Google Play untuk **Tanukonomy** (aplikasi Flutter di
repo `arkariz/Saldough`).

Situs statis Astro, dua bahasa (Indonesia di `/`, Inggris di `/en/`),
tanpa JavaScript di sisi klien, tanpa cookie, tanpa analitik di peramban
(statistik lalu lintas hanya dari proksi Cloudflare, lihat ADR-003).

## Menjalankan

```sh
npm install
npm run dev      # http://localhost:4321
npm run check    # pemeriksaan tipe Astro
npm run build    # hasil di dist/
npm run preview  # menyajikan dist/
```

Node 22 atau lebih baru.

## Halaman

| Indonesia | Inggris | Isi |
|---|---|---|
| `/` | `/en/` | Landing |
| `/pasang/` | `/en/get-the-app/` | Pasang dari Google Play (`/beta/` dialihkan ke sini) |
| `/privasi/` | `/en/privacy/` | Kebijakan privasi (wajib untuk Play Console) |
| `/syarat/` | `/en/terms/` | Syarat dan ketentuan |

## Yang perlu diisi pemilik

Semua ada di `src/config.ts`:

- `SITE_URL` dan `BASE_PATH` — sekarang domain sendiri
  (`https://tanukonomy.app` + `/`), dihosting GitHub Pages lewat
  `public/CNAME`. Kalau domain berubah, ganti ketiganya bersamaan
  (`SITE_URL`, `public/CNAME`, baris `Sitemap:` di `public/robots.txt`). Jalur internal wajib lewat
  `path()` atau `withBase()`, jangan tulis `/...` mentah.
- `CONTACT_EMAIL` — alamat kontak di footer, halaman uji coba, dan
  dokumen hukum.
- `PLAY_STORE_URL` — halaman Google Play; semua tombol "Pasang di Google Play"
  dan JSON-LD (`installUrl`) memakainya lewat `playUrl()`.
- `LEGAL_EFFECTIVE_DATE` — ubah setiap kali isi kebijakan privasi atau
  syarat berubah.

## Struktur

```
src/
  config.ts            nilai yang bergantung keputusan pemilik
  i18n/{id,en}.ts      seluruh teks landing dan halaman pasang (en.ts wajib bertipe Dict)
  i18n/index.ts        slug per bahasa, helper bahasa
  layouts/Base.astro   <head> SEO: canonical, hreflang, OG, JSON-LD
  layouts/Legal.astro  kerangka halaman hukum
  components/          Home, Download, Shot (tangkapan layar), ClayIcon, ...
  pages/               rute; halaman hukum ditulis langsung per bahasa
  assets/shots/        tangkapan layar listing Play v2 (lihat tools/screenshots)
  assets/clay/         ikon dan maskot clay 3D dari aplikasi
  assets/blog/         ilustrasi artikel (tools/blog/make_svgs.py)
public/                font woff2 (subset latin), ikon, og/, robots.txt
tools/og/              template dan skrip render gambar Open Graph
tools/screenshots/     cara memperbarui tangkapan layar dari repo aplikasi
tools/blog/            generator ilustrasi artikel
docs/                  ADR dan daftar tugas situs
```

## Deploy

Sementara di **GitHub Pages**, disajikan di `tanukonomy.app` lewat
`public/CNAME`. Setiap push ke `main` menjalankan
`.github/workflows/deploy.yml` (check, build, deploy); branch lain tidak
men-deploy. Syarat sekali atur di GitHub: Settings → Pages → Source:
**GitHub Actions**, dan repo publik (Pages untuk repo privat butuh GitHub
Pro).

DNS dan proksi ada di **Cloudflare** (record A ke GitHub Pages, mode
Proxied, SSL/TLS **Full**). Statistik lalu lintas: dashboard Cloudflare →
Analytics & Logs → Traffic. Setelan wajib mati dan cara memeriksanya ada di
[ADR-003](docs/adr/0003-statistik-lalu-lintas-lewat-proksi-cloudflare.md).

## Branch

Hanya satu branch jangka panjang: **`main`**, dan itu satu-satunya sumber
deploy. Perubahan dikerjakan di branch pendek (`claude/...`, `fitur/...`),
digabung ke `main` lewat PR, lalu branch-nya dihapus. Jangan membuat
branch deploy terpisah.

Tujuan akhirnya tetap Cloudflare Pages di domain sendiri (lihat
[ADR-001](docs/adr/0001-astro-statis-di-cloudflare-pages.md)).
