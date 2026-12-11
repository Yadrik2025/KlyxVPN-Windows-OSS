$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$size = 256
$bmp = [System.Drawing.Bitmap]::new($size, $size)
$gfx = [System.Drawing.Graphics]::FromImage($bmp)
$gfx.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$gfx.Clear([System.Drawing.Color]::Transparent)
$shape = [System.Drawing.Drawing2D.GraphicsPath]::new()
$shape.AddArc(14,14,70,70,180,90)
$shape.AddArc(172,14,70,70,270,90)
$shape.AddArc(172,172,70,70,0,90)
$shape.AddArc(14,172,70,70,90,90)
$shape.CloseFigure()
$gradient = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
  [System.Drawing.Rectangle]::new(14,14,228,228),
  [System.Drawing.ColorTranslator]::FromHtml('#16b8ff'),
  [System.Drawing.ColorTranslator]::FromHtml('#007ad9'), 48.0)
$gfx.FillPath($gradient,$shape)
$points = @(
  [System.Drawing.Point]::new(128,49),
  [System.Drawing.Point]::new(189,72),
  [System.Drawing.Point]::new(183,142),
  [System.Drawing.Point]::new(161,180),
  [System.Drawing.Point]::new(128,203),
  [System.Drawing.Point]::new(95,180),
  [System.Drawing.Point]::new(73,142),
  [System.Drawing.Point]::new(67,72)
)
$gfx.FillPolygon([System.Drawing.Brushes]::White, [System.Drawing.Point[]]$points)
$stroke = [System.Drawing.Pen]::new(
 [System.Drawing.ColorTranslator]::FromHtml('#007ad9'), 13)
$stroke.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$stroke.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$stroke.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$check = @(
 [System.Drawing.Point]::new(99,127),
 [System.Drawing.Point]::new(120,148),
 [System.Drawing.Point]::new(158,106)
)
$gfx.DrawLines($stroke,[System.Drawing.Point[]]$check)
$target = Join-Path $root 'windows\runner\resources\app_icon.ico'
$png = Join-Path $root 'assets\brand\klyx_shield_256.png'
$bmp.Save($png,[System.Drawing.Imaging.ImageFormat]::Png)
$pngBytes = [System.IO.File]::ReadAllBytes($png)
$stream = [System.IO.File]::Create($target)
$writer = [System.IO.BinaryWriter]::new($stream)
try {
  $writer.Write([uint16]0)
  $writer.Write([uint16]1)
  $writer.Write([uint16]1)
  $writer.Write([byte]0)
  $writer.Write([byte]0)
  $writer.Write([byte]0)
  $writer.Write([byte]0)
  $writer.Write([uint16]1)
  $writer.Write([uint16]32)
  $writer.Write([uint32]$pngBytes.Length)
  $writer.Write([uint32]22)
  $writer.Write($pngBytes)
} finally {
  $writer.Dispose()
}
$gfx.Dispose();$gradient.Dispose();$shape.Dispose();$stroke.Dispose();$bmp.Dispose()
Copy-Item $target (Join-Path $root 'assets\icons\app_icon.ico') -Force
Write-Output ('PNG_BYTES='+(Get-Item $png).Length)
Write-Output ('ICO_BYTES='+(Get-Item $target).Length)
Write-Output ('ICO_HASH='+(Get-FileHash $target -Algorithm SHA256).Hash)
