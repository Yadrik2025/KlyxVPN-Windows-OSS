; Self-contained offline KlyxVPN Setup for Windows x64.
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"
!include "FileFunc.nsh"

Var DesktopShortcutEnabled

!define MUI_ICON "${__FILEDIR__}\..\windows\runner\resources\app_icon.ico"
!define MUI_UNICON "${__FILEDIR__}\..\windows\runner\resources\app_icon.ico"

; Branded artwork generated from the KlyxVPN logo.
; MUI2 uses a 164x314 welcome bitmap and a 150x57 header.
!define MUI_WELCOMEFINISHPAGE_BITMAP "${__FILEDIR__}\artwork\welcome.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${__FILEDIR__}\artwork\welcome.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${__FILEDIR__}\artwork\header.bmp"
!define MUI_HEADERIMAGE_UNBITMAP "${__FILEDIR__}\artwork\header.bmp"
!define APP_RELEASE "${__FILEDIR__}\..\build\windows\x64\runner\Release"
!define WG_MSI "${__FILEDIR__}\third_party\wireguard-amd64-1.1.1.msi"
!define VERIFY_SCRIPT "${__FILEDIR__}\Verify-WireGuard.ps1"
!define THIRD_PARTY "${__FILEDIR__}\THIRD_PARTY_NOTICES.txt"

Name "KlyxVPN"
OutFile "${__FILEDIR__}\..\dist\KlyxVPN-Setup-0.5.30-Core.exe"
InstallDir "$PROGRAMFILES64\KlyxVPN Classic"
InstallDirRegKey HKLM "Software\KlyxVPNClassic" "InstallDir"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
CRCCheck on
ShowInstDetails show
ShowUninstDetails show
BrandingText "KlyxVPN  ·  Powered by WireGuard"
VIProductVersion "0.5.30.0"
VIAddVersionKey "ProductName" "KlyxVPN"
VIAddVersionKey "CompanyName" "KlyxVPN"
VIAddVersionKey "LegalCopyright" "Copyright 2026 KlyxVPN"
VIAddVersionKey "FileDescription" "KlyxVPN installer with official WireGuard"
VIAddVersionKey "FileVersion" "0.5.30"

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "$(KLYX_WELCOME_TITLE)"
!define MUI_WELCOMEPAGE_TEXT "$(KLYX_WELCOME_TEXT)"
!define MUI_DIRECTORYPAGE_TEXT_TOP "$(KLYX_DIRECTORY_TEXT)"
!define MUI_FINISHPAGE_TITLE "$(KLYX_FINISH_TITLE)"
!define MUI_FINISHPAGE_TEXT "$(KLYX_FINISH_TEXT)"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Ukrainian"
!insertmacro MUI_LANGUAGE "English"

; Ukrainian and English, selected by NSIS from the Windows locale.
LangString KLYX_WELCOME_TITLE ${LANG_UKRAINIAN} "KlyxVPN"
LangString KLYX_WELCOME_TITLE ${LANG_ENGLISH} "KlyxVPN"
LangString KLYX_WELCOME_TEXT ${LANG_UKRAINIAN} "Ваш приватний інтернет починається тут.$\r$\n$\r$\nМайстер встановить KlyxVPN та, якщо потрібно, офіційний рушій WireGuard.$\r$\n$\r$\nВаші наявні VPN-профілі та налаштування залишаться без змін.$\r$\n$\r$\nНатисніть «Далі», щоб продовжити."
LangString KLYX_WELCOME_TEXT ${LANG_ENGLISH} "Your private connection starts here.$\r$\n$\r$\nThis wizard installs KlyxVPN and, if needed, the official WireGuard engine.$\r$\n$\r$\nExisting VPN profiles and settings will be preserved.$\r$\n$\r$\nClick Next to continue."
LangString KLYX_DIRECTORY_TEXT ${LANG_UKRAINIAN} "Оберіть папку для KlyxVPN. Якщо програма вже встановлена, залиште попередню папку."
LangString KLYX_DIRECTORY_TEXT ${LANG_ENGLISH} "Choose the KlyxVPN folder. For upgrades, keep the existing destination."
LangString KLYX_FINISH_TITLE ${LANG_UKRAINIAN} "KlyxVPN готовий до роботи"
LangString KLYX_FINISH_TITLE ${LANG_ENGLISH} "KlyxVPN is ready"
LangString KLYX_FINISH_TEXT ${LANG_UKRAINIAN} "KlyxVPN успішно встановлено.$\r$\n$\r$\nВідкрийте програму через ярлик на робочому столі, увійдіть в акаунт та оберіть VPN-сервер.$\r$\n$\r$\nWireGuard і ваші збережені профілі залишаються доступними."
LangString KLYX_FINISH_TEXT ${LANG_ENGLISH} "KlyxVPN has been installed successfully.$\r$\n$\r$\nOpen the desktop shortcut, sign in, and choose a VPN location.$\r$\n$\r$\nWireGuard and your existing VPN profiles remain available."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "KlyxVPN requires 64-bit Windows."
    Abort
  ${EndIf}
  SetRegView 64
  SetShellVarContext all
  ; The dark UI installer manages its own per-user desktop shortcut.
  StrCpy $DesktopShortcutEnabled "1"
  ${GetParameters} $R0
  ${GetOptions} $R0 "/DESKTOPSHORTCUT=" $R1
  ${If} $R1 == "0"
    StrCpy $DesktopShortcutEnabled "0"
  ${EndIf}
FunctionEnd

Section "Close previous KlyxVPN versions" SecOldClients
  SectionIn RO
  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File "/oname=Close-LegacyClients.ps1" "${__FILEDIR__}\Close-LegacyClients.ps1"
  nsExec::ExecToStack '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$PLUGINSDIR\Close-LegacyClients.ps1"'
  Pop $R0
  Pop $R1
  ${If} $R0 == "44"
    MessageBox MB_ICONEXCLAMATION "An active KlyxVPN tunnel was detected. Disconnect VPN before updating KlyxVPN."
    Abort
  ${ElseIf} $R0 == "3"
    MessageBox MB_YESNO|MB_ICONQUESTION "Older KlyxVPN apps are running and may leave duplicate tray icons. Close the old KlyxVPN windows now? VPN server settings will not be changed." IDYES closeLegacy IDNO cancelLegacy
cancelLegacy:
    MessageBox MB_ICONINFORMATION "Close older KlyxVPN versions before installing to avoid duplicate tray icons."
    Abort
closeLegacy:
    nsExec::ExecToStack '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$PLUGINSDIR\Close-LegacyClients.ps1" -CloseOld'
    Pop $R0
    Pop $R1
    ${If} $R0 != "0"
      MessageBox MB_ICONSTOP "Could not close older KlyxVPN processes (exit $R0). Please close them and retry."
      Abort
    ${EndIf}
  ${ElseIf} $R0 != "0"
    MessageBox MB_ICONSTOP "KlyxVPN process safety check failed (exit $R0)."
    Abort
  ${EndIf}
SectionEnd

Section "WireGuard VPN engine" SecWireGuard
  SectionIn RO
  IfFileExists "$PROGRAMFILES64\WireGuard\wireguard.exe" 0 installWireGuard
  IfFileExists "$PROGRAMFILES64\WireGuard\wg.exe" 0 installWireGuard
  DetailPrint "WireGuard already installed: preserving the existing installation."
  Goto wireguardReady

installWireGuard:
  DetailPrint "Installing official WireGuard 1.1.1..."
  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File "/oname=wireguard-amd64-1.1.1.msi" "${WG_MSI}"
  File "/oname=Verify-WireGuard.ps1" "${VERIFY_SCRIPT}"

  ; Ensure the bundled MSI has a valid WireGuard LLC signature and the pinned hash.
  nsExec::ExecToStack '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$PLUGINSDIR\Verify-WireGuard.ps1" "$PLUGINSDIR\wireguard-amd64-1.1.1.msi"'
  Pop $R0
  Pop $R1
  ${If} $R0 != "0"
    DetailPrint "WireGuard signature check failed (exit $R0)."
    MessageBox MB_ICONSTOP "WireGuard integrity verification failed. KlyxVPN installation stopped."
    SetErrorLevel 20
    Abort
  ${EndIf}

  ; Run only the official, unmodified Windows MSI. No standalone WireGuard UI on launch.
  ExecWait '"$SYSDIR\msiexec.exe" /i "$PLUGINSDIR\wireguard-amd64-1.1.1.msi" /qn /norestart DO_NOT_LAUNCH=1' $R0
  ${If} $R0 == 3010
    DetailPrint "WireGuard requested a Windows reboot."
    SetRebootFlag true
  ${ElseIf} $R0 != 0
    DetailPrint "WireGuard MSI failed with code $R0."
    MessageBox MB_ICONSTOP "WireGuard installation failed (Windows Installer code $R0). KlyxVPN has not been installed."
    SetErrorLevel $R0
    Abort
  ${EndIf}
  IfFileExists "$PROGRAMFILES64\WireGuard\wireguard.exe" +3 0
    MessageBox MB_ICONSTOP "wireguard.exe was not found after installation."
    Abort
  IfFileExists "$PROGRAMFILES64\WireGuard\wg.exe" +3 0
    MessageBox MB_ICONSTOP "wg.exe was not found after installation."
    Abort

wireguardReady:
  DetailPrint "Official WireGuard VPN engine is ready."
SectionEnd

Section "KlyxVPN application" SecKlyx
  SectionIn RO
  SetOutPath "$INSTDIR"
  File /r "${APP_RELEASE}\*"
  File "${THIRD_PARTY}"
  ; Manrope is distributed under the SIL Open Font License 1.1.
  File /oname=OFL-Manrope.txt "${__FILEDIR__}\..\assets\fonts\OFL-Manrope.txt"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKLM "Software\KlyxVPNClassic" "InstallDir" "$INSTDIR"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "DisplayName" "KlyxVPN"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "DisplayVersion" "0.5.30"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "Publisher" "KlyxVPN"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "DisplayIcon" '"$INSTDIR\KlyxVPN-Classic.exe"'
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "NoModify" 1
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic" "NoRepair" 1

  CreateDirectory "$SMPROGRAMS\KlyxVPN"
  CreateShortCut "$SMPROGRAMS\KlyxVPN\KlyxVPN.lnk" "$INSTDIR\KlyxVPN-Classic.exe"
  CreateShortCut "$SMPROGRAMS\KlyxVPN\Uninstall KlyxVPN.lnk" "$INSTDIR\Uninstall.exe"
  ${If} $DesktopShortcutEnabled == "1"
    ClearErrors
    CreateShortCut "$DESKTOP\KlyxVPN.lnk" "$INSTDIR\KlyxVPN-Classic.exe"
    ${If} ${Errors}
      DetailPrint "Warning: desktop shortcut creation failed."
    ${Else}
      IfFileExists "$DESKTOP\KlyxVPN.lnk" +2 0
        DetailPrint "Warning: desktop shortcut does not exist."
    ${EndIf}
  ${EndIf}
  DetailPrint "KlyxVPN installed successfully."
SectionEnd

Function un.onInit
  SetRegView 64
  SetShellVarContext all
FunctionEnd

Section "Uninstall"
  ; Remove either a shared desktop shortcut or the per-user shortcut created
  ; by the branded bootstrapper. VPN configs and other shortcuts are untouched.
  Delete "$DESKTOP\KlyxVPN.lnk"
  SetShellVarContext current
  Delete "$DESKTOP\KlyxVPN.lnk"
  SetShellVarContext all
  Delete "$SMPROGRAMS\KlyxVPN\KlyxVPN.lnk"
  Delete "$SMPROGRAMS\KlyxVPN\Uninstall KlyxVPN.lnk"
  RMDir "$SMPROGRAMS\KlyxVPN"
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\KlyxVPNClassic"
  DeleteRegKey HKLM "Software\KlyxVPNClassic"
  RMDir /r "$INSTDIR"
  ; Keep independent WireGuard installation, tunnels, and local credentials.
  DetailPrint "WireGuard remains installed for other VPN connections."
SectionEnd
