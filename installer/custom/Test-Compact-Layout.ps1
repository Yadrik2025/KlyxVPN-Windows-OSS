$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Xaml
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $root 'KlyxInstaller.xaml'
function Create-Window {
  $stream = [IO.File]::OpenRead($source)
  try { return [Windows.Markup.XamlReader]::Load($stream) }
  finally { $stream.Dispose() }
}
foreach ($dimensions in @(@(930,600),@(820,490),@(720,425))) {
  $win = Create-Window
  $win.Width = $dimensions[0]
  $win.Height = $dimensions[1]
  $win.Show()
  $win.UpdateLayout()
  $combo=$win.FindName('LanguageCombo')
  $scroll=$win.FindName('ContentScroll')
  if ($combo.ActualHeight -gt 41) { throw "Language selection height exceeds 41 DIP" }
  if ($combo.ActualWidth -gt 285) { throw "Language selector too wide" }
  $resources=$win.Resources
  foreach($name in @('FlagUk','FlagRu','FlagEn','FlagPl','FlagNl')) {
    $asset=$resources[$name]
    if ($null -eq $asset) { throw "Missing vector flag $name" }
  }
  for ($i = 0; $i -lt $combo.Items.Count; ++$i) {
    $entry=$combo.Items[$i]
    if($entry.Content.Children.Count -ne 2) { throw "Missing flag or label for language $i" }
    $img=$entry.Content.Children[0].Child
    if ($null -eq $img.Source) { throw "Empty flag source for language $i" }
    $combo.SelectedIndex=$i
    $win.UpdateLayout()
    if ($null -eq $combo.SelectionBoxItem) { throw "Selected language blank: $i" }
  }
  $combo.IsDropDownOpen=$true
  $win.UpdateLayout()
  $popup=$combo.Template.FindName('PART_Popup',$combo)
  if ($null -eq $popup -or -not $popup.IsOpen) { throw 'Dark menu popup unavailable' }
  $combo.IsDropDownOpen=$false
  $win.FindName('LanguagePanel').Visibility='Collapsed'
  $win.FindName('AgreementPanel').Visibility='Visible'
  $win.UpdateLayout()
  $scroll.ScrollToBottom()
  $win.UpdateLayout()
  $check=$win.FindName('AgreementCheck')
  $foot=$win.FindName('MainButton')
  $bottom=$check.TranslatePoint((New-Object System.Windows.Point(0,$check.ActualHeight)),$win).Y
  $footerTop=$foot.TranslatePoint((New-Object System.Windows.Point(0,0)),$win).Y - 13
  if ($bottom -gt ($footerTop + 2)) { throw "Checkbox clipped by footer at $($win.Width)x$($win.Height): bottom=$bottom, footer=$footerTop" }
  if ($check.ActualHeight -lt 22) { throw "Checkbox unusable at $($win.Width)x$($win.Height)" }
  Write-Output "RESPONSIVE_OK=$($win.Width)x$($win.Height) SCROLLABLE=$($scroll.ScrollableHeight) CHECK_BOTTOM=$bottom FOOTER_TOP=$footerTop"
  $win.Close()
}
Write-Output 'COMPACT_LANGUAGE_AND_RESPONSIVE_LAYOUT_PASS'
