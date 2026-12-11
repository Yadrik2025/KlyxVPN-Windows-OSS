#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

namespace {
constexpr wchar_t kWindowTitle[] = L"KlyxVPN";
constexpr wchar_t kSingleInstanceMutex[] = L"Local\\KlyxVPN.Classic.Desktop.SingleInstance";

// On a second launch, raise the existing window instead of creating a new
// Flutter engine and another notification-area icon.
void ActivateExistingWindow() {
  HWND existing = ::FindWindowW(nullptr, kWindowTitle);
  if (existing == nullptr) return;
  ::ShowWindow(existing, SW_RESTORE);
  ::ShowWindow(existing, SW_SHOW);
  ::SetForegroundWindow(existing);
}
}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t* command_line, _In_ int show_command) {
  HANDLE singleton = ::CreateMutexW(nullptr, FALSE, kSingleInstanceMutex);
  if (singleton == nullptr) {
    // A denied mutex also indicates an instance in a different integrity
    // context. Avoid starting a second VPN controller.
    return EXIT_FAILURE;
  }
  if (::GetLastError() == ERROR_ALREADY_EXISTS) {
    ActivateExistingWindow();
    ::CloseHandle(singleton);
    return EXIT_SUCCESS;
  }

  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");
  std::vector<std::string> arguments = GetCommandLineArguments();
  project.set_dart_entrypoint_arguments(std::move(arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(650, 565);
  if (!window.Create(kWindowTitle, origin, size)) {
    ::CoUninitialize();
    ::CloseHandle(singleton);
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  ::CloseHandle(singleton);
  return EXIT_SUCCESS;
}
