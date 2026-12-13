#!/usr/bin/env bash
# Quick checks for Sistem Aduan. Exit code 0 = all passed.
set -u

gagal=0

lulus() { echo "LULUS: $1"; }
ralat() { echo "GAGAL: $1"; gagal=1; }

# 1. Required files exist
for fail in index.html style.css app.js VERSION CHANGELOG.md; do
  if [ -f "$fail" ]; then
    lulus "$fail wujud"
  else
    ralat "$fail tiada"
  fi
done

# 2. VERSION is MAJOR.MINOR.PATCH
versi=$(tr -d '[:space:]' < VERSION 2>/dev/null)
if [[ "$versi" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  lulus "VERSION '$versi' ikut format MAJOR.MINOR.PATCH"
else
  ralat "VERSION '$versi' bukan format MAJOR.MINOR.PATCH"
fi

# 3. The form has all its fields
for medan in nama emel kategori aduan; do
  if grep -q "name=\"$medan\"" index.html; then
    lulus "medan '$medan' ada dalam index.html"
  else
    ralat "medan '$medan' tiada dalam index.html"
  fi
done

# 4. No TODO left in the page
if grep -q "TODO" index.html; then
  ralat "masih ada TODO dalam index.html"
else
  lulus "tiada TODO dalam index.html"
fi

if [ "$gagal" -ne 0 ]; then
  echo "Ujian GAGAL"
  exit 1
fi
echo "Semua ujian LULUS"
