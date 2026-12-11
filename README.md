# KlyxVPN for Windows

KlyxVPN is a Windows desktop client for the KlyxVPN service. It uses WireGuard and connects to the API at [klyx.life](https://klyx.life/). Connecting to the service requires an active KlyxVPN account and access to a VPN location. This repository contains the Windows client and installer sources for version `0.5.30+58`.

## Build

Use Windows x64 with Visual Studio, the Desktop development with C++ workload, a Windows SDK, and Flutter 3.50.1 on your PATH. Run the build from the project root.

```powershell
.\Build-KlyxVPN.ps1
```

The script runs static analysis and tests before compiling the client and the installer. The installer build obtains the WireGuard MSI and NSIS toolchain from their pinned upstream locations and checks their SHA-256 hashes. The bundled WireGuard MSI retains its upstream signature. See the [third-party notices](installer/THIRD_PARTY_NOTICES.txt).

The GitHub Actions workflow produces unsigned build artifacts for review. The existing website Beta installer is unsigned. The managed Windows update channel requires publisher approval.

## Code signing policy

We are preparing an application to the SignPath Foundation for the Windows client. SignPath has not approved or signed this build. If approved, Windows releases will be built from this repository by GitHub Actions and reviewed by the project maintainer before signing. Windows releases and changes are listed on the [official updates page](https://klyx.life/updates/). See the [KlyxVPN privacy policy](https://klyx.life/privacy.html) for account and service data.

## License

The original Windows client and installer source in this repository use [GPL-3.0-only](LICENSE). Third-party components retain their respective licenses. The bundled Manrope font uses its [OFL license](assets/fonts/OFL-Manrope.txt).
