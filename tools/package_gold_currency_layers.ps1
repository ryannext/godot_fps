Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$sourcePath = "C:/Users/lin17/AppData/Local/Temp/codex-clipboard-56c02b1a-35d0-42f1-8340-79cb18ac3279.png"
$exportRoot = Join-Path $root "exports/gold_currency_layers"
$layerOut = Join-Path $exportRoot "layers"
$zipPath = Join-Path $root "exports/gold_currency_layers.zip"

if (Test-Path -LiteralPath $exportRoot) {
    Remove-Item -LiteralPath $exportRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $layerOut | Out-Null

function New-Canvas([int]$w, [int]$h) {
    $bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    return @{ Bitmap = $bmp; Graphics = $g }
}

function New-Color([string]$hex, [int]$alpha = 255) {
    $value = $hex.TrimStart("#")
    return [System.Drawing.Color]::FromArgb(
        $alpha,
        [Convert]::ToInt32($value.Substring(0, 2), 16),
        [Convert]::ToInt32($value.Substring(2, 2), 16),
        [Convert]::ToInt32($value.Substring(4, 2), 16)
    )
}

function New-RoundedRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $d = $r * 2
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function Save-Png($canvas, [string]$path) {
    $canvas.Graphics.Dispose()
    $canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $canvas.Bitmap.Dispose()
}

function Crop-WithMask(
    [System.Drawing.Bitmap]$src,
    [string]$name,
    [int]$x,
    [int]$y,
    [int]$w,
    [int]$h,
    [string]$maskKind
) {
    $canvas = New-Canvas $w $h
    for ($yy = 0; $yy -lt $h; $yy++) {
        for ($xx = 0; $xx -lt $w; $xx++) {
            $px = $src.GetPixel($x + $xx, $y + $yy)
            $alpha = 255

            if ($maskKind -eq "ellipse") {
                $cx = ($w - 1) / 2.0
                $cy = ($h - 1) / 2.0
                $rx = $w / 2.0
                $ry = $h / 2.0
                $dist = [Math]::Sqrt([Math]::Pow(($xx - $cx) / $rx, 2) + [Math]::Pow(($yy - $cy) / $ry, 2))
                if ($dist -gt 1.0) {
                    $alpha = 0
                } elseif ($dist -gt 0.92) {
                    $alpha = [int](255 * (1.0 - (($dist - 0.92) / 0.08)))
                }
            } elseif ($maskKind -eq "text") {
                $brightness = [Math]::Max($px.R, [Math]::Max($px.G, $px.B))
                $blueLift = $px.B - [Math]::Max($px.R, $px.G)
                if ($brightness -lt 105 -and $blueLift -lt 20) {
                    $alpha = 0
                } elseif ($brightness -lt 150) {
                    $alpha = [Math]::Max(0, [Math]::Min(255, ($brightness - 105) * 6))
                }
            }

            if ($alpha -gt 0) {
                $canvas.Bitmap.SetPixel($xx, $yy, [System.Drawing.Color]::FromArgb($alpha, $px.R, $px.G, $px.B))
            }
        }
    }
    Save-Png $canvas (Join-Path $layerOut "$name.png")
}

function Draw-Image([System.Drawing.Graphics]$g, [string]$path, [int]$x, [int]$y) {
    $img = [System.Drawing.Image]::FromFile($path)
    try {
        $g.DrawImage($img, $x, $y, $img.Width, $img.Height)
    } finally {
        $img.Dispose()
    }
}

$src = [System.Drawing.Bitmap]::FromFile($sourcePath)
try {
    $w = $src.Width
    $h = $src.Height

    $capsule = New-Canvas $w $h
    $g = $capsule.Graphics
    $path = New-RoundedRectPath 6 6 252 66 33
    $fillBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        ([System.Drawing.RectangleF]::new(6, 6, 252, 66)),
        (New-Color "#08172d" 242),
        (New-Color "#031024" 242),
        [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $g.FillPath($fillBrush, $path)
    $fillBrush.Dispose()

    foreach ($spec in @(
        @{ Color = "#7596c2"; Alpha = 190; Width = 2.0; Inset = 0 },
        @{ Color = "#182b49"; Alpha = 240; Width = 2.0; Inset = 5 },
        @{ Color = "#b8d8ff"; Alpha = 55; Width = 1.0; Inset = 2 }
    )) {
        $p = if ($spec.Inset -eq 0) {
            $path
        } else {
            New-RoundedRectPath (6 + $spec.Inset) (6 + $spec.Inset) (252 - $spec.Inset * 2) (66 - $spec.Inset * 2) ([Math]::Max(2, 33 - $spec.Inset))
        }
        $pen = [System.Drawing.Pen]::new((New-Color $spec.Color $spec.Alpha), $spec.Width)
        $g.DrawPath($pen, $p)
        $pen.Dispose()
        if ($spec.Inset -ne 0) {
            $p.Dispose()
        }
    }
    $path.Dispose()
    Save-Png $capsule (Join-Path $layerOut "01_capsule_bg.png")

    Crop-WithMask $src "02_coin_icon" 23 17 42 42 "ellipse"
    Crop-WithMask $src "03_label_number" 87 18 102 42 "text"
    Crop-WithMask $src "04_plus_icon" 210 18 42 42 "ellipse"

    $preview = New-Canvas $w $h
    Draw-Image $preview.Graphics (Join-Path $layerOut "01_capsule_bg.png") 0 0
    Draw-Image $preview.Graphics (Join-Path $layerOut "02_coin_icon.png") 23 17
    Draw-Image $preview.Graphics (Join-Path $layerOut "03_label_number.png") 87 18
    Draw-Image $preview.Graphics (Join-Path $layerOut "04_plus_icon.png") 210 18
    Save-Png $preview (Join-Path $exportRoot "gold_currency_preview.png")

    $manifest = [ordered]@{
        package = "gold_currency_layers"
        sourceReference = $sourcePath
        sourceSize = @{ width = $w; height = $h }
        transparentBackground = $true
        composition = @{
            width = $w
            height = $h
            backgroundOutsideRemoved = $true
        }
        layers = @(
            @{ order = 1; id = "capsule_bg"; file = "layers/01_capsule_bg.png"; x = 0; y = 0; width = $w; height = $h; type = "rebuild"; notes = "Rounded capsule background only: fill, border, inner highlight. No icon/text/plus." },
            @{ order = 2; id = "coin_icon"; file = "layers/02_coin_icon.png"; x = 23; y = 17; width = 42; height = 42; type = "cutout"; notes = "Coin icon cut as an independent transparent circular layer." },
            @{ order = 3; id = "label_number"; file = "layers/03_label_number.png"; x = 87; y = 18; width = 102; height = 42; type = "cutout"; notes = "Number label raster cutout. In-engine text can replace this layer." },
            @{ order = 4; id = "plus_icon"; file = "layers/04_plus_icon.png"; x = 210; y = 18; width = 42; height = 42; type = "cutout"; notes = "Plus button/icon cut as an independent transparent circular layer." }
        )
        nineSlice = @{
            capsule_bg = @{ left = 33; top = 33; right = 33; bottom = 33 }
        }
        preview = "gold_currency_preview.png"
    }
    $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $exportRoot "manifest.json") -Encoding UTF8

    @"
# Gold Currency Layer Test

This is a single-widget layer split for review.

Layer order:

1. `layers/01_capsule_bg.png`: rounded capsule background, external lobby background removed.
2. `layers/02_coin_icon.png`: coin icon as a separate transparent layer.
3. `layers/03_label_number.png`: number label as a separate transparent layer.
4. `layers/04_plus_icon.png`: plus icon as a separate transparent layer.

`gold_currency_preview.png` recomposes the layers at the coordinates in `manifest.json`.
"@ | Set-Content -LiteralPath (Join-Path $exportRoot "README.md") -Encoding UTF8

    if (Test-Path -LiteralPath $zipPath) {
        Remove-Item -LiteralPath $zipPath -Force
    }
    Compress-Archive -Path (Join-Path $exportRoot "*") -DestinationPath $zipPath -Force
    Write-Output $zipPath
} finally {
    $src.Dispose()
}
