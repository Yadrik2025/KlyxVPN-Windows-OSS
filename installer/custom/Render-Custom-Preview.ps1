$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Xaml
$root=Split-Path -Parent $MyInvocation.MyCommand.Path
$exe=(Resolve-Path (Join-Path $root '..\..\dist\KlyxVPN-Setup-0.5.1.exe')).Path
$assembly=[Reflection.Assembly]::LoadFrom($exe)
$type=$assembly.GetType('KlyxInstaller',$true)
$instance=[Activator]::CreateInstance($type,$true)
$field=$type.GetField('window',[Reflection.BindingFlags]'Instance,NonPublic')
$win=$field.GetValue($instance)
$win.Show()
$win.UpdateLayout()
$bmp=New-Object System.Windows.Media.Imaging.RenderTargetBitmap(930,578,96,96,[System.Windows.Media.PixelFormats]::Pbgra32)
$bmp.Render($win)
$encoder=New-Object System.Windows.Media.Imaging.PngBitmapEncoder
$encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bmp))
$out=Join-Path $root 'custom-installer-preview.png'
$stream=[System.IO.File]::Create($out)
try {$encoder.Save($stream)} finally {$stream.Dispose()}
$win.Close()
Write-Output "PREVIEW_READY=$out"
Write-Output "SIZE=$((Get-Item $out).Length)"