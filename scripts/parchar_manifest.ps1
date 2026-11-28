# Agrega permisos y usesCleartextTraffic a AndroidManifest.xml (idempotente).
$ruta = Join-Path $PSScriptRoot '..\android\app\src\main\AndroidManifest.xml'
if (-not (Test-Path $ruta)) { Write-Host 'No se encontro AndroidManifest.xml'; exit 1 }
$ruta = (Resolve-Path $ruta).Path
$xml = Get-Content $ruta -Raw

$permisos = @(
  '<uses-permission android:name="android.permission.INTERNET"/>',
  '<uses-permission android:name="android.permission.CAMERA"/>',
  '<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>',
  '<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>',
  '<uses-feature android:name="android.hardware.camera" android:required="false"/>'
)

$nuevos = @()
foreach ($p in $permisos) {
  $nombre = [regex]::Match($p, 'android:name="([^"]+)"').Groups[1].Value
  if ($xml -notmatch [regex]::Escape($nombre)) { $nuevos += '    ' + $p }
}

if ($nuevos.Count -gt 0) {
  $bloque = "`r`n" + ($nuevos -join "`r`n")
  $re = [regex]'(<manifest[^>]*>)'
  $xml = $re.Replace($xml, ('$1' + $bloque), 1)
  Write-Host ('  + {0} permiso(s) agregado(s)' -f $nuevos.Count)
} else {
  Write-Host '  Permisos ya presentes.'
}

if ($xml -notmatch 'usesCleartextTraffic') {
  $re2 = [regex]'<application'
  $xml = $re2.Replace($xml, '<application android:usesCleartextTraffic="true"', 1)
  Write-Host '  + usesCleartextTraffic agregado'
} else {
  Write-Host '  usesCleartextTraffic ya presente.'
}

[System.IO.File]::WriteAllText($ruta, $xml, (New-Object System.Text.UTF8Encoding($false)))
exit 0
