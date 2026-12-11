# KlyxVPN Custom Setup — Windows x64 (0.4.1)

## Main package
`dist\KlyxVPN-Setup-0.4.1-Custom.exe` is the **fully custom, dark-blue KlyxVPN installer** (native WPF UI on Windows .NET Framework 4.8). It embeds an offline NSIS backend and the original KlyxVPN shield PNG. There is no standard white NSIS wizard in the customer flow.

The welcome screen offers two checkboxes, **both enabled by default**:
- Create / repair a desktop shortcut.
- Open KlyxVPN after successful installation.

The UI includes the branded welcome, install-progress and success screens, custom buttons, Windows x64 check, admin manifest and checks for an active WireGuard tunnel. It asks for approval before closing older KlyxVPN desktop processes and never terminates an active KlyxVPN tunnel on its own. UI-only tests can be run without installing.

The backend is `dist\KlyxVPN-Setup-0.4.1-Classic.exe` (offline, classic fallback only). The custom UI runs it in silent mode with `/S /DESKTOPSHORTCUT=0` so it performs actual installation, registration, uninstallation wiring and bundled WireGuard verification, while the UI controls per-user desktop shortcut creation and verifies that the .lnk exists. If the user desktop cannot be written, the common desktop is tried. The classic backend still creates its shortcut by default when run directly.

## Build
From the project root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-KlyxVPN.ps1
```

Build only the setup, reusing an existing Flutter Windows release:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\installer\custom\Build-Custom-Setup.ps1
```

Compile the custom UI against a validated, already-built NSIS backend:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\installer\custom\Build-Custom-Setup.ps1 -SkipBackend
```

UI smoke-test without installation:

```powershell
powershell.exe -NoProfile -Sta -ExecutionPolicy Bypass -File .\installer\custom\Test-Custom-UI.ps1
```

The full build validates the app's admin manifest, an official WireGuard 1.1.1 x64 MSI with pinned SHA256 and publisher signature, and a pinned NSIS toolchain. The KlyxVPN app remains installed in Program Files with its existing VPN keys, saved login data and WireGuard services preserved.

## Release notes / safety
- The custom installer **requires administrator elevation through standard UAC**. It does not bypass UAC.
- The KlyxVPN program still needs a valid account, active subscription and working server to form a VPN tunnel. Setup cannot activate an account or guarantee handshake.
- The executable is **not Authenticode code-signed**; Windows may show a SmartScreen reputation warning. Sign the release before public distribution.
- UI/XAML/embedded resource smoke tests do not replace a complete installation and VPN connection test on Windows.
- Do not distribute `KlyxVPN-Setup-0.4.1-Custom.exe` as a verified release until a clean-machine installation, shortcut, uninstallation and real WireGuard connection have been tested.
- Official WireGuard source and licensing: https://github.com/WireGuard/wireguard-windows. Third-party notices are included in the installed application.

WireGuard MSI SHA256: `7BFED60AD61B785C914B38B61555A975488E1D3EC472DBFB2FCDF498FCA75242`.
