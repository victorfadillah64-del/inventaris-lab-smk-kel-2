#!/usr/bin/env bash
# Membuat folder android/ (jika belum ada) dan menyesuaikan konfigurasinya.
# Dipakai oleh GitHub Actions dan bisa dijalankan manual: bash tool/setup_android.sh
set -euo pipefail
cd "$(dirname "$0")/.."

# Logo disimpan sebagai teks base64 agar repo tetap teks murni.
if [ ! -f assets/images/logo.png ]; then
  base64 -d assets/images/logo.png.b64 > assets/images/logo.png
fi

if [ ! -d android ]; then
  flutter create --platforms=android --org id.sch.smkcibitung1 --project-name inventaris_lab .
fi

MANIFEST=android/app/src/main/AndroidManifest.xml

# Izin internet wajib ada di build RELEASE (flutter create hanya menaruhnya di debug).
if ! grep -q 'android.permission.INTERNET' "$MANIFEST"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$MANIFEST"
fi

# Nama aplikasi di launcher
sed -i 's#android:label="[^"]*"#android:label="Inventaris Lab"#' "$MANIFEST"

flutter pub get
dart run flutter_launcher_icons
echo "Android scaffold siap."
