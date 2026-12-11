$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Xaml
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $root 'KlyxInstaller.xaml'
$stream = [IO.File]::OpenRead($source)
try {
  $win = [Windows.Markup.XamlReader]::Load($stream)
} finally { $stream.Dispose() }
$combo = $win.FindName('LanguageCombo')
$combo.SelectedIndex = 0
$win.Show()
$win.UpdateLayout()
if ($combo.ActualHeight -ge 44) {throw ('Language dropdown still oversized: '+$combo.ActualHeight)}
$bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(930,600,96,96,[System.Windows.Media.PixelFormats]::Pbgra32)
$bmp.Render($win)
$encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
$encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bmp))
$out = Join-Path $root 'flag-language-046-preview.png'
$stream = [IO.File]::Create($out)
try {$encoder.Save($stream)} finally {$stream.Dispose()}
$win.Close()
Write-Output "FLAG_PREVIEW=$out"
Write-Output "COMBO_HEIGHT=$($combo.ActualHeight)"
