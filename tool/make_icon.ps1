<#
    Renders the OyunRadar launcher art with System.Drawing, so the project has
    no external asset or network dependency:

        powershell -ExecutionPolicy Bypass -File tool/make_icon.ps1
        dart run flutter_launcher_icons

    Produces a transparent, inset legacy icon plus a transparent, inset
    foreground for the Android adaptive icon (the adaptive mask only keeps the
    centre ~66% of the canvas, so the artwork is scaled and re-centred for that
    layer).
#>

param(
    [switch]$SkipSquare
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$size = 1024
$outDir = Join-Path $PSScriptRoot '..\assets\icon'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function New-RadarBitmap {
    param(
        [System.Drawing.Bitmap]$Target,
        [double]$Scale = 1.0,
        [bool]$PaintBackground = $true
    )

    $g = [System.Drawing.Graphics]::FromImage($Target)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)

    if ($PaintBackground) {
        # Deep violet into near black.
        $top = [System.Drawing.Color]::FromArgb(255, 34, 18, 66)
        $bottom = [System.Drawing.Color]::FromArgb(255, 8, 8, 13)
        $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $top, $bottom, 90)
        $g.FillRectangle($bg, $rect)
        $bg.Dispose()
    }

    # Work in a coordinate space where the radar sits at the canvas centre.
    $g.TranslateTransform([float]($size / 2), [float]($size / 2))
    $g.ScaleTransform([float]$Scale, [float]$Scale)
    $g.TranslateTransform(-512.0, -596.0)

    $cx = 512
    $cy = 596
    $full = New-Object System.Drawing.Rectangle(-1024, -1024, 3072, 3072)

    # Radar sweep wedge, very transparent, gives the icon depth.
    $sweepStart = 218.0
    $sweepSweep = 96.0
    $sweepPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $sweepPath.AddLine($cx, $cy,
        [int]($cx + 470 * [Math]::Cos([Math]::PI * ($sweepStart + $sweepSweep) / 180)),
        [int]($cy + 470 * [Math]::Sin([Math]::PI * ($sweepStart + $sweepSweep) / 180)))
    $sweepPath.AddArc($cx - 470, $cy - 470, 940, 940, [float]($sweepStart + $sweepSweep), [float](-$sweepSweep))
    $sweepPath.CloseFigure()
    $sweepBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush($sweepPath)
    $sweepBrush.CenterColor = [System.Drawing.Color]::FromArgb(70, 124, 77, 255)
    $sweepBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 34, 211, 238))
    $g.FillRectangle($sweepBrush, $full)
    $sweepBrush.Dispose()
    $sweepPath.Dispose()

    # Concentric radar rings.
    foreach ($radius in 150, 275, 400) {
        $color = if ($radius -eq 150) {
            [System.Drawing.Color]::FromArgb(235, 139, 92, 246)
        } elseif ($radius -eq 275) {
            [System.Drawing.Color]::FromArgb(180, 34, 211, 238)
        } else {
            [System.Drawing.Color]::FromArgb(110, 34, 211, 238)
        }
        $pen = New-Object System.Drawing.Pen($color, 20)
        $g.DrawArc($pen, $cx - $radius, $cy - $radius, 2 * $radius, 2 * $radius, 200.0, 320.0)
        $pen.Dispose()
    }

    # Crosshair through the centre.
    $crossPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(90, 255, 255, 255), 8)
    $g.DrawLine($crossPen, $cx - 430, $cy, $cx + 430, $cy)
    $g.DrawLine($crossPen, $cx, $cy - 430, $cx, $cy + 430)
    $crossPen.Dispose()

    # Detected signal: glowing violet halo with a cyan core.
    $glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $glowPath.AddEllipse(560, 300, 240, 240)
    $glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
    $glow.CenterColor = [System.Drawing.Color]::FromArgb(160, 139, 92, 246)
    $glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 139, 92, 246))
    $g.FillRectangle($glow, 540, 280, 280, 280)
    $glow.Dispose()
    $glowPath.Dispose()

    $core = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 34, 211, 238))
    $g.FillEllipse($core, 636, 376, 88, 88)
    $core.Dispose()
    $coreInner = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $g.FillEllipse($coreInner, 664, 404, 32, 32)
    $coreInner.Dispose()

    $g.Dispose()
}

if (-not $SkipSquare) {
    $art = New-Object System.Drawing.Bitmap($size, $size)
    New-RadarBitmap -Target $art

    $square = New-Object System.Drawing.Bitmap($size, $size)
    $composite = [System.Drawing.Graphics]::FromImage($square)
    $composite.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $composite.DrawImage($art, 64, 64, 896, 896)
    $composite.Dispose()
    $art.Dispose()

    $path = Join-Path $outDir 'app_icon.png'
    $square.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $square.Dispose()
    Write-Host "wrote $path"
}

# Adaptive foreground: transparent, shrunk into the safe zone.
$foreground = New-Object System.Drawing.Bitmap($size, $size)
New-RadarBitmap -Target $foreground -Scale 0.62 -PaintBackground:$false
$fgPath = Join-Path $outDir 'app_icon_foreground.png'
$foreground.Save($fgPath, [System.Drawing.Imaging.ImageFormat]::Png)
$foreground.Dispose()
Write-Host "wrote $fgPath"
