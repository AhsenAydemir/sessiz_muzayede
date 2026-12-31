# pubspec.lock'taki doğrudan bağımlılık sürümlerini ve Flutter/Dart sürümünü
# prompts/03-quality/paketler-ve-surumler.md içindeki SURUMLER bloğuna yazar.
# Kullanım (proje kökünde): powershell -ExecutionPolicy Bypass -File tools\surumleri_yaz.ps1

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$lockPath = Join-Path $root 'pubspec.lock'
$basePath = Join-Path $root 'prompts\03-quality\paketler-ve-surumler.md'

if (-not (Test-Path $lockPath)) { throw "pubspec.lock yok. Önce 'flutter pub get' çalıştır." }

$packages = @('firebase_core','firebase_auth','cloud_firestore','provider','go_router','intl','google_fonts','url_launcher','image_picker','shared_preferences','permission_handler','geolocator','flutter_map','latlong2')
$lock = Get-Content $lockPath -Raw -Encoding UTF8
$lines = @()

$verLines = @(& flutter --version 2>$null)
$flutterLine = ($verLines | Where-Object { $_ -match '^Flutter' } | Select-Object -First 1)
$dartLine = ($verLines | Where-Object { $_ -match 'Dart' } | Select-Object -First 1)
$lines += "Flutter: $flutterLine"
$lines += "Dart:    $dartLine"
$lines += ""
$lines += "dependencies (pubspec.lock):"

foreach ($p in $packages) {
  $m = [regex]::Match($lock, "(?ms)^  $([regex]::Escape($p)):\s*\r?\n.*?^    version: `"([^`"]+)`"")
  if ($m.Success) { $lines += ("  {0}: {1}" -f $p, $m.Groups[1].Value) }
  else { $lines += ("  {0}: (bulunamadı)" -f $p) }
}
$lines += "  flutter_localizations: sdk: flutter"
$lines += ""
$lines += ("Yazılma tarihi: {0}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'))

$base = Get-Content $basePath -Raw -Encoding UTF8
$block = "# >>> SURUMLER_BASLANGIC`r`n" + ($lines -join "`r`n") + "`r`n# <<< SURUMLER_BITIS"
$new = [regex]::Replace($base, '(?s)# >>> SURUMLER_BASLANGIC.*?# <<< SURUMLER_BITIS', [System.Text.RegularExpressions.MatchEvaluator]{ param($x) $block })
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText($basePath, $new, $utf8NoBom)

Write-Host "Sürümler yazıldı:" -ForegroundColor Green
$lines | ForEach-Object { Write-Host $_ }
