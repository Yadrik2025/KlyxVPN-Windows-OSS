$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Xaml
$path = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) '..\..\dist\KlyxVPN-Setup-0.5.1.exe'
$assembly = [Reflection.Assembly]::LoadFrom((Resolve-Path $path).Path)
$names = @($assembly.GetManifestResourceNames())
foreach ($name in @('KlyxBackend.exe','KlyxInstaller.xaml','KlyxLogo.png')) {
  if ($name -notin $names) { throw "MISSING_RESOURCE=$name" }
  Write-Output "RESOURCE_OK=$name"
}
$type = $assembly.GetType('KlyxInstaller', $true)
$instance = [Activator]::CreateInstance($type,$true)
$field = $type.GetField('window', [Reflection.BindingFlags]'Instance,NonPublic')
$window = $field.GetValue($instance)
foreach ($name in @(
  'LanguagePanel','LanguageCombo','WelcomePanel','AgreementPanel',
  'AgreementText','AgreementCheck','PrivacyButton','BackButton',
  'ProgressPanel','DonePanel','ShortcutCheck','LaunchCheck',
  'MainButton','LogoImage','DoneTitle'
)) {
  if ($null -eq $window.FindName($name)) { throw "MISSING_UI=$name" }
  Write-Output "UI_OK=$name"
}

$main = $window.FindName('MainButton')
$back = $window.FindName('BackButton')
$agree = $window.FindName('AgreementCheck')
$lang = $window.FindName('LanguageCombo')

if ($window.FindName('ShortcutCheck').IsChecked -ne $true) { throw 'Shortcut checkbox default OFF' }
if ($window.FindName('LaunchCheck').IsChecked -ne $true) { throw 'Launch checkbox default OFF' }
if ($window.FindName('LanguagePanel').Visibility -ne 'Visible') { throw 'Language step not first' }
if ($agree.IsChecked -ne $false) { throw 'Agreement must be unchecked by default' }
if ($lang.Items.Count -ne 5) { throw 'Expected 5 language choices' }

$expected = @{
  uk = 'Оберіть мову встановлення'
  ru = 'Выберите язык установки'
  en = 'Choose your installation language'
  pl = 'Wybierz język instalacji'
  nl = 'Kies de installatietaal'
}
foreach ($language in @('uk','ru','en','pl','nl')) {
  for ($i = 0; $i -lt $lang.Items.Count; $i++) {
    if ($lang.Items[$i].Tag -eq $language) { $lang.SelectedIndex = $i; break }
  }
  if ($window.FindName('LanguageTitle').Text -ne $expected[$language]) {
    throw "Language translation failed: $language"
  }
  if ($window.FindName('AgreementText').Text.Length -lt 450) { throw "Agreement missing: $language" }
  if ($window.FindName('PrivacyButton').Content -notmatch '↗') { throw 'Missing privacy link' }
  Write-Output "LANGUAGE_OK=$language"
}
# Tests must NEVER click Install or start the Core installer.
$stepEnum = $type.GetNestedType('SetupStep', [Reflection.BindingFlags]'NonPublic')
$method = $type.GetMethod('ShowStep', [Reflection.BindingFlags]'NonPublic,Instance')
if ($null -eq $stepEnum -or $null -eq $method) { throw 'Step navigation missing' }
$agreementStep = [Enum]::Parse($stepEnum,'Agreement')
[void]$method.Invoke($instance, @($agreementStep))
if ($window.FindName('AgreementPanel').Visibility -ne 'Visible') { throw 'Agreement panel not displayed' }
if ($main.IsEnabled) { throw 'SECURITY FAIL: installer enabled before acceptance' }
if ($back.Visibility -ne 'Visible') { throw 'Back button must be present' }
Write-Output 'AGREEMENT_BLOCKS_INSTALL=PASS'
$agree.IsChecked = $true
if (-not $main.IsEnabled) { throw 'Installer not enabled after consent' }
$lang.SelectedIndex = 0
if ($agree.IsChecked -ne $false -or $main.IsEnabled) {
  throw 'SECURITY FAIL: agreement remained accepted after language change'
}
Write-Output 'LANGUAGE_CHANGE_REQUIRES_NEW_CONSENT=PASS'
$agree.IsChecked = $true
if (-not $main.IsEnabled) { throw 'Cannot accept new terms' }
$agree.IsChecked = $false
if ($main.IsEnabled) { throw 'SECURITY FAIL: unchecking consent did not block install' }
Write-Output 'AGREEMENT_REQUIRES_CHECK=PASS'
$window.Close()
Write-Output 'CUSTOM_UI_CONSTRUCTOR_PASS'
