# build.ps1 — Inject benjix.jpg into fusion2026.html → fusion2026.deploy.html
# Usage: ./build.ps1
# Requires: benjix.jpg in the same folder (not tracked in git)

$src   = Join-Path $PSScriptRoot "benjix.jpg"
$input = Join-Path $PSScriptRoot "fusion2026.html"
$out   = Join-Path $PSScriptRoot "fusion2026.deploy.html"

if (-not (Test-Path $src)) {
    Write-Error "benjix.jpg not found. Place it in $PSScriptRoot and retry."
    exit 1
}

# Resize to 600px wide, 72% JPEG quality, encode as base64
Add-Type -AssemblyName System.Drawing
$img   = [System.Drawing.Image]::FromFile($src)
$ratio = 600.0 / [Math]::Max($img.Width, $img.Height)
$w     = [int]($img.Width  * $ratio)
$h     = [int]($img.Height * $ratio)
$bmp   = New-Object System.Drawing.Bitmap($w, $h)
$g     = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($img, 0, 0, $w, $h)
$g.Dispose(); $img.Dispose()

$codec  = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$params = New-Object System.Drawing.Imaging.EncoderParameters(1)
$params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]72)
$ms     = New-Object System.IO.MemoryStream
$bmp.Save($ms, $codec, $params)
$bmp.Dispose()

$b64     = "data:image/jpeg;base64," + [Convert]::ToBase64String($ms.ToArray())
$ms.Dispose()

# Inject into HTML
$html    = [System.IO.File]::ReadAllText($input, [System.Text.UTF8Encoding]::new($false))
$injected = $html -replace 'src="" data-inject="benjix"', "src=`"$b64`""

[System.IO.File]::WriteAllText($out, $injected, [System.Text.UTF8Encoding]::new($false))

$kb = [math]::Round((Get-Item $out).Length / 1KB)
Write-Host "Done -> fusion2026.deploy.html ($kb KB) - upload this to Netlify."
