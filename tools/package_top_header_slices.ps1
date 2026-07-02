Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$sourceDir = Join-Path $root "assets/ui/lobby_slices"
$exportRoot = Join-Path $root "exports/top_header_slices"
$componentOut = Join-Path $exportRoot "components"
$layerOut = Join-Path $exportRoot "sublayers"
$zipPath = Join-Path $root "exports/top_header_slices.zip"

if (Test-Path -LiteralPath $exportRoot) {
    Remove-Item -LiteralPath $exportRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $componentOut, $layerOut | Out-Null

$headerComponents = @(
    "profile_panel",
    "avatar_frame",
    "rank_badge_panel",
    "currency_pill",
    "top_icon_button"
)

foreach ($name in $headerComponents) {
    Copy-Item -LiteralPath (Join-Path $sourceDir "components/$name.png") -Destination $componentOut -Force
    foreach ($suffix in @("fill", "stroke", "glow")) {
        $src = Join-Path $sourceDir "sublayers/${name}_${suffix}.png"
        if (Test-Path -LiteralPath $src) {
            Copy-Item -LiteralPath $src -Destination $layerOut -Force
        }
    }
}

function Draw-Image([System.Drawing.Graphics]$g, [string]$file, [int]$x, [int]$y) {
    $img = [System.Drawing.Image]::FromFile($file)
    try {
        $g.DrawImage($img, $x, $y, $img.Width, $img.Height)
    } finally {
        $img.Dispose()
    }
}

$preview = [System.Drawing.Bitmap]::new(1672, 142, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($preview)
$g.Clear([System.Drawing.Color]::Transparent)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

Draw-Image $g (Join-Path $componentOut "profile_panel.png") 16 15
Draw-Image $g (Join-Path $componentOut "rank_badge_panel.png") 405 14
foreach ($x in @(542, 790, 1032)) {
    Draw-Image $g (Join-Path $componentOut "currency_pill.png") $x 26
}
foreach ($x in @(1276, 1372, 1472, 1568)) {
    Draw-Image $g (Join-Path $componentOut "top_icon_button.png") $x 22
}
$g.Dispose()
$preview.Save((Join-Path $exportRoot "top_header_rebuild_preview.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$preview.Dispose()

$manifest = [ordered]@{
    package = "top_header_slices"
    sourceReference = "C:/Users/lin17/AppData/Local/Temp/codex-clipboard-7a06e73a-731e-4ecb-8521-357ef9fd1b63.png"
    sourceSize = @{ width = 1672; height = 941 }
    headerArea = @{ x = 0; y = 0; width = 1672; height = 142 }
    transparentBackground = $true
    excludedContent = @("icons", "numbers", "plus signs", "text labels", "notification badge", "full background")
    directCropGameReady = @()
    directCropReferenceOnly = @(
        @{
            name = "top header screenshot area"
            reason = "Reference only. The original screenshot has text, icons, numbers, plus signs, and background pixels baked into the header."
        }
    )
    mustRebuild = @(
        "profile_panel",
        "avatar_frame",
        "rank_badge_panel",
        "currency_pill",
        "top_icon_button"
    )
    files = [ordered]@{
        components = @(
            "components/profile_panel.png",
            "components/avatar_frame.png",
            "components/rank_badge_panel.png",
            "components/currency_pill.png",
            "components/top_icon_button.png"
        )
        sublayers = @(
            "sublayers/profile_panel_fill.png",
            "sublayers/profile_panel_stroke.png",
            "sublayers/profile_panel_glow.png",
            "sublayers/avatar_frame_fill.png",
            "sublayers/avatar_frame_stroke.png",
            "sublayers/avatar_frame_glow.png",
            "sublayers/rank_badge_panel_fill.png",
            "sublayers/rank_badge_panel_stroke.png",
            "sublayers/rank_badge_panel_glow.png",
            "sublayers/currency_pill_fill.png",
            "sublayers/currency_pill_stroke.png",
            "sublayers/currency_pill_glow.png",
            "sublayers/top_icon_button_fill.png",
            "sublayers/top_icon_button_stroke.png",
            "sublayers/top_icon_button_glow.png"
        )
        preview = "top_header_rebuild_preview.png"
    }
    layout = @(
        @{ id = "profile_panel"; file = "components/profile_panel.png"; x = 16; y = 15; width = 506; height = 124 },
        @{ id = "avatar_frame"; file = "components/avatar_frame.png"; x = 30; y = 27; width = 92; height = 92 },
        @{ id = "rank_badge_panel"; file = "components/rank_badge_panel.png"; x = 405; y = 14; width = 112; height = 132 },
        @{ id = "currency_gold"; file = "components/currency_pill.png"; x = 542; y = 26; width = 226; height = 62 },
        @{ id = "currency_gem"; file = "components/currency_pill.png"; x = 790; y = 26; width = 226; height = 62 },
        @{ id = "currency_energy"; file = "components/currency_pill.png"; x = 1032; y = 26; width = 226; height = 62 },
        @{ id = "mail_button"; file = "components/top_icon_button.png"; x = 1276; y = 22; width = 76; height = 76 },
        @{ id = "gift_button"; file = "components/top_icon_button.png"; x = 1372; y = 22; width = 76; height = 76 },
        @{ id = "friends_button"; file = "components/top_icon_button.png"; x = 1472; y = 22; width = 76; height = 76 },
        @{ id = "settings_button"; file = "components/top_icon_button.png"; x = 1568; y = 22; width = 76; height = 76 }
    )
    nineSlice = [ordered]@{
        profile_panel = @{ left = 24; top = 24; right = 24; bottom = 24 }
        avatar_frame = @{ left = 10; top = 10; right = 10; bottom = 10 }
        rank_badge_panel = @{ left = 22; top = 22; right = 22; bottom = 22 }
        currency_pill = @{ left = 31; top = 31; right = 31; bottom = 31 }
        top_icon_button = @{ left = 12; top = 12; right = 12; bottom = 12 }
    }
}

$manifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $exportRoot "manifest.json") -Encoding UTF8

@"
# Top Header Slice Package

This package contains only the top header UI blocks rebuilt from the reference image.
It is not imported into Godot and can be used by Unity, Cocos, or Godot as standalone transparent PNG assets.

## Included

- Player/profile panel
- Avatar frame
- Rank badge panel
- Currency pill frame
- Top square icon button frame
- Fill/stroke/glow sublayers for each block
- `top_header_rebuild_preview.png` transparent layout preview
- `manifest.json` with positions and 9-slice margins

## Excluded

Icons, text, numbers, plus signs, notification badge, and the full background are intentionally excluded.

## Crop Decision

No game-ready direct crops are included. The source screenshot is flattened, so direct crops would contain baked text/icons/background. These header pieces were rebuilt as clean transparent components.
"@ | Set-Content -LiteralPath (Join-Path $exportRoot "README.md") -Encoding UTF8

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}
Compress-Archive -Path (Join-Path $exportRoot "*") -DestinationPath $zipPath -Force

Write-Output $zipPath
