#!/usr/bin/env bash
# Memeriksa situs produksi. Keluar dengan kode 1 kalau ada yang gagal.
# Pakai: bash scripts/cek-situs.sh [URL_DASAR]
set -u
BASE="${1:-https://tanukonomy.app}"
HOST="${BASE#https://}"
fail=0

ok()  { echo "OK    $1"; }
bad() { echo "GAGAL $1"; echo "::error::$1"; fail=1; }

# Halaman penting: status 200 dan memuat penanda isi (bukan halaman kosong/404).
cek_halaman() {
  local path="$1" penanda="$2" body code
  body="$(mktemp)"
  code="$(curl -sS -L --max-time 20 --retry 2 --retry-delay 5 -o "$body" -w '%{http_code}' "$BASE$path" 2>&1)" || code="curl-error"
  if [ "$code" != "200" ]; then
    bad "$path status $code (harusnya 200)"
  elif ! grep -qi -- "$penanda" "$body"; then
    bad "$path 200 tapi tidak memuat \"$penanda\""
  else
    ok "$path"
  fi
  rm -f "$body"
}

cek_halaman "/"                     "Tanukonomy"
cek_halaman "/en/"                  "Tanukonomy"
cek_halaman "/pasang/"              "Google Play"
cek_halaman "/privasi/"             "Tanukonomy"
cek_halaman "/en/privacy/"          "Tanukonomy"
cek_halaman "/syarat/"              "Tanukonomy"
cek_halaman "/sitemap-index.xml"    "sitemap"
cek_halaman "/robots.txt"           "Sitemap"

# Sertifikat TLS: peringatan kalau sisa masa berlaku kurang dari 14 hari.
exp="$(echo | openssl s_client -servername "$HOST" -connect "$HOST:443" 2>/dev/null \
  | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)"
if [ -z "$exp" ]; then
  bad "sertifikat TLS tidak terbaca"
else
  sisa=$(( ( $(date -d "$exp" +%s) - $(date +%s) ) / 86400 ))
  if [ "$sisa" -lt 14 ]; then bad "sertifikat TLS habis dalam $sisa hari ($exp)"; else ok "TLS sisa $sisa hari"; fi
fi

exit "$fail"
