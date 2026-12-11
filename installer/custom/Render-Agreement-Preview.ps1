$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Xaml
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$path = (Resolve-Path (Join-Path $root '..\..\dist\KlyxVPN-Setup-0.5.1.exe')).Path
$assembly = [Reflection.Assembly]::LoadFrom($path)
$type = $assembly.GetType('KlyxInstaller', $true)
$instance = [Activator]::CreateInstance($type, $true)
$field = $type.GetField('window', [Reflection.BindingFlags]'Instance,NonPublic')
$win = $field.GetValue($instance)
$win.Show()
$combo = $win.FindName('LanguageCombo')
for ($i = 0; $i -lt $combo.Items.Count; $i++) {
    if ($combo.Items[$i].Tag -eq 'ru') {
        $combo.SelectedIndex = $i
        break
    }
}
$stepEnum = $type.GetNestedType('SetupStep', [Reflection.BindingFlags]'NonPublic')
$method = $type.GetMethod('ShowStep', [Reflection.BindingFlags]'NonPublic,Instance')
[void]$method.Invoke($instance, @([Enum]::Parse($stepEnum, 'Agreement')))
$win.UpdateLayout()
$bitmap = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(930,578,96,96,[System.Windows.Media.PixelFormats]::Pbgra32)
$bitmap.Render($win)
$encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
$encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
$out = Join-Path $root 'custom-agreement-preview.png'
$stream = [System.IO.File]::Create($out)
try { $encoder.Save($stream) } finally { $stream.Dispose() }
$win.Close()
Write-Output "AGREEMENT_PREVIEW=$out"
Write-Output "FILE_BYTES=$((Get-Item $out).Length)"
