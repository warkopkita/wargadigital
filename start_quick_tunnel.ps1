$ErrorActionPreference = 'SilentlyContinue'
$cf = 'C:\Program Files (x86)\cloudflared\cloudflared.exe'
$root = 'C:\Users\moham\Downloads\rt'
$out = Join-Path $root 'cf_quick_live_out.log'
$err = Join-Path $root 'cf_quick_live_err.log'
$urlFile = Join-Path $root 'API_TUNNEL_URL.txt'

# Hentikan sisa proses tunnel login/quick lama yang menggantung (bukan backend PHP)
Get-Process -Name cloudflared -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

foreach ($f in @($out, $err)) { if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force } }

$p = Start-Process -FilePath $cf -ArgumentList 'tunnel', '--protocol', 'http2', '--url', 'http://127.0.0.1:8007' -RedirectStandardOutput $out -RedirectStandardError $err -WindowStyle Hidden -PassThru
Write-Host "TUNNEL_PID=$($p.Id)"

$url = $null
for ($i = 1; $i -le 20; $i++) {
    Start-Sleep -Seconds 3
    $text = ''
    foreach ($f in @($out, $err)) { if (Test-Path -LiteralPath $f) { $text += [System.IO.File]::ReadAllText($f) } }
    $m = [regex]::Matches($text, 'https://[a-z0-9-]+\.trycloudflare\.com') | Select-Object -Last 1
    if ($m) { $url = $m.Value; break }
    if (-not (Get-Process -Id $p.Id -ErrorAction SilentlyContinue)) { Write-Host "PROSES MATI pada percobaan $i"; break }
}
Write-Host "QUICK_URL=$url"

if ($url) {
    Set-Content -LiteralPath $urlFile -Value $url -Encoding UTF8
    Start-Sleep -Seconds 5
    $eps = @('/api/stats', '/api/organization-structure', '/api/work-programs')
    foreach ($e in $eps) {
        $code = curl.exe -s -o NUL -w '%{http_code}' --max-time 25 "$url$e"
        Write-Host "PUBLIK $e HTTP $code"
    }
}
Write-Host '---LOG-ERR-TAIL---'
if (Test-Path -LiteralPath $err) { Get-Content -LiteralPath $err -Tail 8 }
Write-Host '---LOG-OUT-TAIL---'
if (Test-Path -LiteralPath $out) { Get-Content -LiteralPath $out -Tail 8 }
