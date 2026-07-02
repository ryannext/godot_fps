Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root "assets/ui/lobby_slices"
$componentDir = Join-Path $outDir "components"
$layerDir = Join-Path $outDir "sublayers"
New-Item -ItemType Directory -Force -Path $componentDir, $layerDir | Out-Null

function New-BitmapCanvas([int]$w, [int]$h) {
    $bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    return @{ Bitmap = $bmp; Graphics = $g }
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

function New-Color($hex, [int]$alpha = 255) {
    $value = $hex.TrimStart("#")
    return [System.Drawing.Color]::FromArgb(
        $alpha,
        [Convert]::ToInt32($value.Substring(0, 2), 16),
        [Convert]::ToInt32($value.Substring(2, 2), 16),
        [Convert]::ToInt32($value.Substring(4, 2), 16)
    )
}

function Save-Png($canvas, [string]$path) {
    $canvas.Graphics.Dispose()
    $canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $canvas.Bitmap.Dispose()
}

function Draw-RoundedPanel(
    [string]$name,
    [int]$w,
    [int]$h,
    [int]$radius,
    [string]$fill = "#06182d",
    [int]$fillAlpha = 222,
    [string]$stroke = "#5f83ad",
    [int]$strokeAlpha = 230,
    [float]$strokeWidth = 2.0,
    [string]$glow = "#22f6ff",
    [switch]$cyanGlow,
    [switch]$gradient,
    [switch]$makeLayers
) {
    $paths = @(
        @{ Suffix = ""; Mode = "combined" }
    )
    if ($makeLayers) {
        $paths = @(
            @{ Suffix = "_fill"; Mode = "fill" },
            @{ Suffix = "_stroke"; Mode = "stroke" },
            @{ Suffix = "_glow"; Mode = "glow" },
            @{ Suffix = ""; Mode = "combined" }
        )
    }

    foreach ($entry in $paths) {
        $canvas = New-BitmapCanvas $w $h
        $g = $canvas.Graphics
        $pad = [Math]::Max(4, [Math]::Ceiling($strokeWidth + 3))
        $path = New-RoundedRectPath $pad $pad ($w - $pad * 2) ($h - $pad * 2) $radius

        if ($entry.Mode -eq "combined" -or $entry.Mode -eq "fill") {
            if ($gradient) {
                $rect = [System.Drawing.RectangleF]::new($pad, $pad, $w - $pad * 2, $h - $pad * 2)
                $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
                    $rect,
                    (New-Color "#0f6d90" 236),
                    (New-Color "#072041" 236),
                    [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal
                )
                $g.FillPath($brush, $path)
                $brush.Dispose()
            } else {
                $brush = [System.Drawing.SolidBrush]::new((New-Color $fill $fillAlpha))
                $g.FillPath($brush, $path)
                $brush.Dispose()
            }
        }

        if (($entry.Mode -eq "combined" -or $entry.Mode -eq "glow") -and $cyanGlow) {
            foreach ($spec in @(
                @{ Width = 8.0; Alpha = 45 },
                @{ Width = 4.0; Alpha = 90 }
            )) {
                $pen = [System.Drawing.Pen]::new((New-Color $glow $spec.Alpha), $spec.Width)
                $g.DrawPath($pen, $path)
                $pen.Dispose()
            }
        }

        if ($entry.Mode -eq "combined" -or $entry.Mode -eq "stroke") {
            $pen = [System.Drawing.Pen]::new((New-Color $stroke $strokeAlpha), $strokeWidth)
            $g.DrawPath($pen, $path)
            $pen.Dispose()

            $highlight = [System.Drawing.Pen]::new((New-Color "#b7d5ff" 80), 1.0)
            $inner = New-RoundedRectPath ($pad + 2) ($pad + 2) ($w - ($pad + 2) * 2) ($h - ($pad + 2) * 2) ([Math]::Max(2, $radius - 2))
            $g.DrawPath($highlight, $inner)
            $highlight.Dispose()
            $inner.Dispose()
        }

        $path.Dispose()
        $dir = if ($entry.Suffix -eq "") { $componentDir } else { $layerDir }
        Save-Png $canvas (Join-Path $dir "$name$($entry.Suffix).png")
    }
}

function Draw-ProgressBar([string]$name, [int]$w, [int]$h, [float]$value) {
    $canvas = New-BitmapCanvas $w $h
    $g = $canvas.Graphics
    $track = New-RoundedRectPath 2 2 ($w - 4) ($h - 4) ([Math]::Floor($h / 2))
    $trackBrush = [System.Drawing.SolidBrush]::new((New-Color "#10243e" 220))
    $g.FillPath($trackBrush, $track)
    $trackBrush.Dispose()

    $fillW = [Math]::Max($h, [Math]::Floor(($w - 4) * $value))
    $fillPath = New-RoundedRectPath 2 2 $fillW ($h - 4) ([Math]::Floor($h / 2))
    $fillBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        ([System.Drawing.RectangleF]::new(2, 2, $fillW, $h - 4)),
        (New-Color "#38f6ee" 255),
        (New-Color "#1aa8ff" 255),
        [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal
    )
    $g.FillPath($fillBrush, $fillPath)
    $fillBrush.Dispose()
    $fillPath.Dispose()

    $pen = [System.Drawing.Pen]::new((New-Color "#54739d" 185), 1.0)
    $g.DrawPath($pen, $track)
    $pen.Dispose()
    $track.Dispose()
    Save-Png $canvas (Join-Path $componentDir "$name.png")
}

function Draw-NavBar() {
    $w = 1104
    $h = 128
    $canvas = New-BitmapCanvas $w $h
    $g = $canvas.Graphics
    $path = New-RoundedRectPath 4 4 ($w - 8) ($h - 8) 26
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        ([System.Drawing.RectangleF]::new(4, 4, $w - 8, $h - 8)),
        (New-Color "#071a31" 238),
        (New-Color "#061228" 238),
        [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $g.FillPath($brush, $path)
    $brush.Dispose()
    $pen = [System.Drawing.Pen]::new((New-Color "#2f6daa" 210), 2.0)
    $g.DrawPath($pen, $path)
    $pen.Dispose()
    for ($i = 1; $i -lt 5; $i++) {
        $x = [int](($w / 5) * $i)
        $linePen = [System.Drawing.Pen]::new((New-Color "#3c5e8c" 120), 1.0)
        $g.DrawLine($linePen, $x, 24, $x - 16, $h - 24)
        $linePen.Dispose()
    }
    $path.Dispose()
    Save-Png $canvas (Join-Path $componentDir "bottom_nav_bar.png")
}

Draw-RoundedPanel "profile_panel" 506 124 24 -makeLayers
Draw-RoundedPanel "avatar_frame" 92 92 10 -fill "#172945" -stroke "#6f8fb7" -makeLayers
Draw-RoundedPanel "rank_badge_panel" 112 132 22 -makeLayers
Draw-RoundedPanel "currency_pill" 226 62 31 -makeLayers
Draw-RoundedPanel "top_icon_button" 76 76 12 -fill "#081a31" -makeLayers
Draw-RoundedPanel "event_card_frame" 382 148 14 -makeLayers
Draw-RoundedPanel "daily_reward_panel" 390 178 16 -makeLayers
Draw-RoundedPanel "daily_reward_cell" 66 112 8 -fill "#0b1e38" -makeLayers
Draw-RoundedPanel "daily_reward_cell_active" 66 112 8 -fill "#083344" -stroke "#20f3ff" -cyanGlow -makeLayers
Draw-RoundedPanel "adventure_banner_frame" 404 176 16 -makeLayers
Draw-RoundedPanel "side_panel" 406 202 16 -makeLayers
Draw-RoundedPanel "team_slot_empty" 82 82 8 -fill "#0c1b32" -makeLayers
Draw-RoundedPanel "team_slot_active" 82 82 8 -fill "#073443" -stroke "#20f3ff" -cyanGlow -makeLayers
Draw-RoundedPanel "invite_button" 112 42 8 -fill "#0c4a79" -stroke "#1d7ab5" -makeLayers
Draw-RoundedPanel "mission_panel" 406 240 16 -makeLayers
Draw-RoundedPanel "mission_row" 315 50 8 -fill "#071a31" -makeLayers
Draw-RoundedPanel "mission_reward_box" 52 50 8 -fill "#081a31" -makeLayers
Draw-RoundedPanel "mode_pill" 180 64 28 -makeLayers
Draw-RoundedPanel "bottom_nav_item" 204 112 18 -fill "#071a31" -makeLayers
Draw-RoundedPanel "start_button" 494 112 16 -stroke "#20f3ff" -cyanGlow -gradient -makeLayers
Draw-ProgressBar "progress_small_66" 260 12 0.66
Draw-ProgressBar "progress_full" 260 12 1.0
Draw-NavBar

$manifest = @{
    source = "C:/Users/lin17/Pictures/[user-attachment].png"
    output = "assets/ui/lobby_slices"
    exportScale = "1x based on 1672x941 reference"
    transparentBackground = $true
    excludedContent = @("icons", "numbers", "plus signs", "text labels", "background city/platform art")
    directCropCandidates = @(
        @{ name = "raw reference banners"; reason = "Can be cropped only as visual reference, but not game-ready because text/icons/art are baked into the flattened source." }
    )
    mustRebuild = @(
        "profile_panel", "currency_pill", "top_icon_button", "event_card_frame", "daily_reward_panel",
        "adventure_banner_frame", "side_panel", "team_slot_empty", "mission_panel", "mission_row",
        "bottom_nav_bar", "start_button"
    )
    nineSlice = @{
        profile_panel = @{ left = 24; top = 24; right = 24; bottom = 24 }
        currency_pill = @{ left = 31; top = 31; right = 31; bottom = 31 }
        top_icon_button = @{ left = 12; top = 12; right = 12; bottom = 12 }
        event_card_frame = @{ left = 14; top = 14; right = 14; bottom = 14 }
        side_panel = @{ left = 16; top = 16; right = 16; bottom = 16 }
        start_button = @{ left = 16; top = 16; right = 16; bottom = 16 }
    }
}
$manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $outDir "slice_manifest.json") -Encoding UTF8
