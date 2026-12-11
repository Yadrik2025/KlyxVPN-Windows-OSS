using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Security.Principal;
using System.ServiceProcess;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using Microsoft.Win32;

internal sealed class KlyxInstaller
{
    private readonly Window window;
    private readonly StackPanel languagePanel, welcome, agreementPanel, progress, done;
    private readonly Button mainButton, backButton, privacyButton, closeButton, minimizeButton;
    private readonly CheckBox shortcutCheck, launchCheck, agreementCheck;
    private readonly TextBlock progressStatus, progressNote, shortcutStatus;
    private readonly ComboBox languageCombo;
    private readonly TextBox agreementText;
    private readonly ScrollViewer contentScroll;
    private enum SetupStep { Language, Welcome, Agreement, Installing, Done }
    private SetupStep step = SetupStep.Language;
    private string uiLanguage = "en";
    private bool isInstalling, installed;
    private string installedExecutable = "";
    private string shortcutDescription = "";

    [STAThread]
    public static void Main()
    {
        var app = new Application();
        try
        {
            var installer = new KlyxInstaller();
            app.Run(installer.window);
        }
        catch (Exception ex)
        {
            MessageBox.Show("Помилка запуску KlyxVPN Setup:\n" + ex.Message,
                "KlyxVPN", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private KlyxInstaller()
    {
        using (Stream s = GetResource("KlyxInstaller.xaml"))
            window = (Window)System.Windows.Markup.XamlReader.Load(s);
        // Fit the installer to the usable desktop on high-DPI / 125-150% Windows.
        // WPF uses device-independent pixels here; avoid any clipping at the taskbar.
        window.Width = Math.Min(930, Math.Max(530, SystemParameters.WorkArea.Width - 24));
        window.Height = Math.Min(600, Math.Max(390, SystemParameters.WorkArea.Height - 24));

        languagePanel = Find<StackPanel>("LanguagePanel");
        welcome = Find<StackPanel>("WelcomePanel");
        agreementPanel = Find<StackPanel>("AgreementPanel");
        progress = Find<StackPanel>("ProgressPanel");
        done = Find<StackPanel>("DonePanel");
        mainButton = Find<Button>("MainButton");
        backButton = Find<Button>("BackButton");
        privacyButton = Find<Button>("PrivacyButton");
        closeButton = Find<Button>("CloseButton");
        minimizeButton = Find<Button>("MinimizeButton");
        shortcutCheck = Find<CheckBox>("ShortcutCheck");
        launchCheck = Find<CheckBox>("LaunchCheck");
        agreementCheck = Find<CheckBox>("AgreementCheck");
        languageCombo = Find<ComboBox>("LanguageCombo");
        agreementText = Find<TextBox>("AgreementText");
        contentScroll = Find<ScrollViewer>("ContentScroll");
        progressStatus = Find<TextBlock>("ProgressStatus");
        progressNote = Find<TextBlock>("ProgressNote");
        shortcutStatus = Find<TextBlock>("ShortcutStatus");
        var logo = Find<Image>("LogoImage");
        using (var stream = GetResource("KlyxLogo.png"))
        {
            var bmp = new BitmapImage();
            bmp.BeginInit();
            bmp.StreamSource = stream;
            bmp.CacheOption = BitmapCacheOption.OnLoad;
            bmp.EndInit();
            bmp.Freeze();
            logo.Source = bmp;
        }
        uiLanguage = KlyxInstallerStrings.Normalize(
            CultureInfo.CurrentUICulture.TwoLetterISOLanguageName);
        foreach (ComboBoxItem item in languageCombo.Items)
        {
            if (String.Equals(item.Tag as string, uiLanguage, StringComparison.Ordinal))
            {
                languageCombo.SelectedItem = item;
                break;
            }
        }
        languageCombo.SelectionChanged += (sender, args) =>
        {
            var selected = languageCombo.SelectedItem as ComboBoxItem;
            if (selected != null) uiLanguage = KlyxInstallerStrings.Normalize(selected.Tag as string);
            // Acceptance must be renewed after viewing terms in another language.
            agreementCheck.IsChecked = false;
            ApplyLanguage();
            ShowStep(step);
        };
        agreementCheck.Checked += (sender, args) => UpdateInstallPermission();
        agreementCheck.Unchecked += (sender, args) => UpdateInstallPermission();
        privacyButton.Click += (sender, args) =>
        {
            try
            {
                Process.Start(new ProcessStartInfo("https://klyx.life/privacy.html")
                {
                    UseShellExecute = true
                });
            }
            catch (Exception e)
            {
                MessageBox.Show(window, e.Message, "KlyxVPN",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
            }
        };
        backButton.Click += (sender, args) =>
        {
            if (isInstalling || installed) return;
            if (step == SetupStep.Agreement) ShowStep(SetupStep.Welcome);
            else if (step == SetupStep.Welcome) ShowStep(SetupStep.Language);
        };
        mainButton.Click += async (sender, args) =>
        {
            if (installed)
            {
                if (launchCheck.IsChecked == true)
                {
                    try { StartVpn(); }
                    catch (Exception e)
                    {
                        MessageBox.Show(window, T("errorLaunch") + e.Message,
                            "KlyxVPN", MessageBoxButton.OK, MessageBoxImage.Warning);
                    }
                }
                window.Close();
                return;
            }
            if (isInstalling) return;
            if (step == SetupStep.Language) ShowStep(SetupStep.Welcome);
            else if (step == SetupStep.Welcome) ShowStep(SetupStep.Agreement);
            else if (step == SetupStep.Agreement)
            {
                if (agreementCheck.IsChecked != true)
                {
                    MessageBox.Show(window, T("errorBeforeConsent"), "KlyxVPN",
                        MessageBoxButton.OK, MessageBoxImage.Information);
                    return;
                }
                await BeginInstallAsync();
            }
        };
        ApplyLanguage();
        ShowStep(SetupStep.Language);
        closeButton.Click += (sender, args) => { if (!isInstalling) window.Close(); };
        minimizeButton.Click += (sender, args) => { if (!isInstalling) window.WindowState = WindowState.Minimized; };
        window.MouseLeftButtonDown += (sender, args) =>
        {
            if (args.ButtonState == MouseButtonState.Pressed && args.GetPosition(window).Y < 60)
                window.DragMove();
        };
        window.Closing += (sender, args) => { if (isInstalling) args.Cancel = true; };
    }

    private T Find<T>(string name) where T : FrameworkElement
    {
        var element = window.FindName(name) as T;
        if (element == null) throw new InvalidOperationException("Missing UI element: " + name);
        return element;
    }

    private string T(string key)
    {
        return KlyxInstallerStrings.Get(uiLanguage, key);
    }

    private void SetText(string controlName, string key)
    {
        Find<TextBlock>(controlName).Text = T(key);
    }

    private void ApplyLanguage()
    {
        SetText("InstallerHeading", "installer");
        SetText("SideHeadline", "sideHeadline");
        SetText("SideSubtitle", "sideSubtitle");
        SetText("LanguageStep", "languageStep");
        SetText("LanguageTitle", "languageTitle");
        SetText("LanguageIntro", "languageIntro");
        SetText("LanguageSelectLabel", "languageSelect");
        SetText("LanguageHint", "languageHint");
        SetText("WelcomeStep", "welcomeStep");
        SetText("WelcomeTitle", "welcomeTitle");
        SetText("WelcomeIntro", "welcomeIntro");
        SetText("ComponentsTitle", "componentsTitle");
        SetText("ComponentApp", "componentApp");
        SetText("ComponentWG", "componentWG");
        SetText("ComponentKeep", "componentKeep");
        shortcutCheck.Content = T("shortcut");
        launchCheck.Content = T("launch");
        SetText("AgreementStep", "agreementStep");
        SetText("AgreementTitle", "agreementTitle");
        SetText("AgreementIntro", "agreementIntro");
        Find<TextBlock>("AgreeText").Text = T("agree");
        agreementText.Text = KlyxInstallerStrings.Rules(uiLanguage);
        agreementText.ScrollToHome();
        privacyButton.Content = T("privacy");
        SetText("ProgressStep", "progressStep");
        SetText("ProgressTitle", "progressTitle");
        progressStatus.Text = T("progressStatus");
        progressNote.Text = T("progressNote");
        SetText("DoneTitle", "doneTitle");
        SetText("DoneDescription", "doneDescription");
        SetText("DoneHint", "doneHint");
        Find<TextBlock>("VersionText").Text = T("version");
    }

    private void ShowStep(SetupStep next)
    {
        step = next;
        languagePanel.Visibility = next == SetupStep.Language ? Visibility.Visible : Visibility.Collapsed;
        welcome.Visibility = next == SetupStep.Welcome ? Visibility.Visible : Visibility.Collapsed;
        agreementPanel.Visibility = next == SetupStep.Agreement ? Visibility.Visible : Visibility.Collapsed;
        progress.Visibility = next == SetupStep.Installing ? Visibility.Visible : Visibility.Collapsed;
        done.Visibility = next == SetupStep.Done ? Visibility.Visible : Visibility.Collapsed;
        backButton.Visibility = next == SetupStep.Welcome || next == SetupStep.Agreement
            ? Visibility.Visible : Visibility.Collapsed;
        backButton.Content = T("back");
        mainButton.Visibility = next == SetupStep.Installing ? Visibility.Collapsed : Visibility.Visible;
        mainButton.Content = next == SetupStep.Agreement ? T("install")
            : next == SetupStep.Done ? T("finish") : T("next");
        contentScroll.ScrollToTop();
        UpdateInstallPermission();
    }

    private void UpdateInstallPermission()
    {
        mainButton.IsEnabled = !isInstalling
            && (step != SetupStep.Agreement || agreementCheck.IsChecked == true);
    }

    private static Stream GetResource(string name)
    {
        var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name);
        if (stream == null) throw new FileNotFoundException("Installer resource missing", name);
        return stream;
    }

    private bool HasActiveTunnel()
    {
        try
        {
            foreach (var service in ServiceController.GetServices())
            {
                try
                {
                    if (String.Equals(service.ServiceName, "WireGuardTunnel$KlyxVPN",
                            StringComparison.OrdinalIgnoreCase)
                        && service.Status == ServiceControllerStatus.Running) return true;
                }
                finally { service.Dispose(); }
            }
        }
        catch (Exception e)
        {
            throw new InvalidOperationException(T("errorComponents") + e.Message);
        }
        return false;
    }

    private bool Preflight()
    {
        if (!new WindowsPrincipal(WindowsIdentity.GetCurrent()).IsInRole(WindowsBuiltInRole.Administrator))
        {
            MessageBox.Show(window, T("errorNoAdmin"),
                "KlyxVPN", MessageBoxButton.OK, MessageBoxImage.Warning);
            return false;
        }
        if (HasActiveTunnel())
        {
            MessageBox.Show(window, T("errorTunnel"),
                "KlyxVPN", MessageBoxButton.OK, MessageBoxImage.Information);
            return false;
        }
        var old = new List<Process>();
        foreach (var n in new [] { "KlyxVPN-Classic", "KlyxVPN-Flat" })
            old.AddRange(Process.GetProcessesByName(n));
        if (old.Count > 0)
        {
            var choice = MessageBox.Show(window, T("errorOpenApp"),
                "KlyxVPN", MessageBoxButton.YesNo, MessageBoxImage.Question);
            if (choice != MessageBoxResult.Yes) return false;
            foreach (var process in old)
            {
                try {
                    if (!process.HasExited) {
                        process.CloseMainWindow();
                        if (!process.WaitForExit(1500)) process.Kill();
                        process.WaitForExit(3000);
                    }
                }
                catch (Exception ex) {
                    MessageBox.Show(window, T("errorCloseApp") + ex.Message,
                        "KlyxVPN", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return false;
                }
                finally { process.Dispose(); }
            }
        }
        return true;
    }

    private async Task BeginInstallAsync()
    {
        // The agreement is mandatory, including before any elevation or file changes.
        if (step != SetupStep.Agreement || agreementCheck.IsChecked != true)
        {
            MessageBox.Show(window, T("errorBeforeConsent"), "KlyxVPN",
                MessageBoxButton.OK, MessageBoxImage.Information);
            return;
        }
        try { if (!Preflight()) return; }
        catch (Exception ex) {
            MessageBox.Show(window, ex.Message, "KlyxVPN", MessageBoxButton.OK, MessageBoxImage.Error);
            return;
        }
        isInstalling = true;
        ShowStep(SetupStep.Installing);
        closeButton.IsEnabled = false;
        minimizeButton.IsEnabled = false;
        backButton.IsEnabled = false;
        progressStatus.Text = T("progressActive");
        bool wantShortcut = shortcutCheck.IsChecked == true;
        try
        {
            var result = await Task.Run(() => InstallCore(wantShortcut));
            installedExecutable = result.Item1;
            shortcutDescription = result.Item2;
            shortcutStatus.Text = shortcutDescription;
            installed = true;
            ShowStep(SetupStep.Done);
        }
        catch (Exception ex)
        {
            progressStatus.Text = T("errorNotFinished");
            progressNote.Text = ex.Message;
            progressNote.TextWrapping = TextWrapping.Wrap;
            MessageBox.Show(window,
                T("errorNotComplete") + ex.Message,
                T("errorTitle"), MessageBoxButton.OK, MessageBoxImage.Error);
            ShowStep(SetupStep.Agreement);
            mainButton.Content = T("retry");
        }
        finally
        {
            isInstalling = false;
            closeButton.IsEnabled = true;
            minimizeButton.IsEnabled = true;
            backButton.IsEnabled = true;
            UpdateInstallPermission();
        }
    }

    private Tuple<string, string> InstallCore(bool createShortcut)
    {
        string tempDir = Path.Combine(Path.GetTempPath(), "Klyx-Setup-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(tempDir);
        string backend = Path.Combine(tempDir, "KlyxVPN-backend.exe");
        try
        {
            using (var source = GetResource("KlyxBackend.exe"))
            using (var output = File.Create(backend))
                source.CopyTo(output);

            var info = new ProcessStartInfo(backend, "/S /DESKTOPSHORTCUT=0");
            info.UseShellExecute = false;
            info.CreateNoWindow = true;
            using (var process = Process.Start(info))
            {
                if (process == null) throw new InvalidOperationException(T("errorProcess"));
                process.WaitForExit();
                if (process.ExitCode != 0)
                    throw new InvalidOperationException(T("errorProcessCode") + process.ExitCode + ".");
            }

            string executable = LocateInstalledExe();
            if (!File.Exists(executable))
                throw new FileNotFoundException(T("errorNoExe"), executable);
            var version = FileVersionInfo.GetVersionInfo(executable).FileVersion;
            if (!MatchesInstalledVersion(version))
                throw new InvalidOperationException(T("errorWrongVersion") + (version ?? T("errorUnknown")));

            string status = T("shortcutNo");
            if (createShortcut)
                status = CreateAndVerifyShortcut(executable);
            return Tuple.Create(executable, status);
        }
        finally
        {
            try { Directory.Delete(tempDir, true); } catch { /* leave temporary payload for cleanup */ }
        }
    }

    private static bool MatchesInstalledVersion(string version)
    {
        using (var stream = GetResource("KlyxExpectedVersion.txt"))
        using (var reader = new StreamReader(stream))
            return String.Equals(version, reader.ReadToEnd().Trim(), StringComparison.Ordinal);
    }

    private static string LocateInstalledExe()
    {
        string dir = null;
        using (var baseKey = RegistryKey.OpenBaseKey(RegistryHive.LocalMachine, RegistryView.Registry64))
        using (var key = baseKey.OpenSubKey(@"Software\KlyxVPNClassic"))
            if (key != null) dir = key.GetValue("InstallDir") as string;
        if (String.IsNullOrWhiteSpace(dir))
            dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), "KlyxVPN Classic");
        return Path.Combine(dir, "KlyxVPN-Classic.exe");
    }

    private string CreateAndVerifyShortcut(string target)
    {
        string[] candidates = new[] {
            Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory),
            Environment.GetFolderPath(Environment.SpecialFolder.CommonDesktopDirectory)
        };
        var errors = new List<string>();
        foreach (string desktop in candidates)
        {
            try
            {
                if (String.IsNullOrWhiteSpace(desktop)) continue;
                Directory.CreateDirectory(desktop);
                string link = Path.Combine(desktop, "KlyxVPN.lnk");
                Type shellType = Type.GetTypeFromProgID("WScript.Shell");
                if (shellType == null) throw new InvalidOperationException(T("errorShell"));
                dynamic shell = Activator.CreateInstance(shellType);
                dynamic shortcut = shell.CreateShortcut(link);
                shortcut.TargetPath = target;
                shortcut.WorkingDirectory = Path.GetDirectoryName(target);
                shortcut.IconLocation = target + ",0";
                shortcut.Description = "KlyxVPN";
                shortcut.Save();
                if (File.Exists(link) && new FileInfo(link).Length > 0)
                {
                    // Retire only shortcuts that point at this exact VPN
                    // executable. Preserve unrelated user-created links.
                    foreach (var folder in candidates)
                    {
                        if (String.IsNullOrWhiteSpace(folder)) continue;
                        var oldLink = Path.Combine(folder, "KlyxVPN Classic.lnk");
                        try
                        {
                            if (!File.Exists(oldLink)) continue;
                            dynamic old = shell.CreateShortcut(oldLink);
                            string oldTarget = old.TargetPath;
                            if (String.Equals(
                                Path.GetFullPath(oldTarget),
                                Path.GetFullPath(target),
                                StringComparison.OrdinalIgnoreCase))
                                File.Delete(oldLink);
                        }
                        catch { /* do not fail the new shortcut */ }
                    }
                    return desktop == candidates[0] ? T("shortcutUser") : T("shortcutCommon");
                }
                throw new IOException(T("errorShortcutMissing"));
            }
            catch (Exception ex) { errors.Add(ex.Message); }
        }
        return T("shortcutFail") + String.Join("; ", errors.ToArray());
    }

    private void StartVpn()
    {
        string target = installedExecutable;
        if (String.IsNullOrWhiteSpace(target)) target = LocateInstalledExe();
        if (!File.Exists(target)) throw new FileNotFoundException(T("errorNoExe"), target);
        var info = new ProcessStartInfo(target);
        info.WorkingDirectory = Path.GetDirectoryName(target);
        info.UseShellExecute = true;
        Process.Start(info);
    }
}