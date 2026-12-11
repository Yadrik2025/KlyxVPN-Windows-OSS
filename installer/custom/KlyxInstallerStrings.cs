using System;
using System.Collections.Generic;

// Installer-only UI strings. The Windows app language remains independent.
internal static class KlyxInstallerStrings
{
  private static readonly string[] Codes = { "uk", "ru", "en", "pl", "nl" };
  private static readonly Dictionary<string, string[]> Labels = new Dictionary<string, string[]>
  {
    {"installer", new [] {"ІНСТАЛЯТОР", "УСТАНОВЩИК", "INSTALLER", "INSTALATOR", "INSTALLATIE"}},
    {"sideHeadline", new [] {"Захист починається\nз одного підключення.", "Защита начинается\nс одного подключения.", "Protection starts\nwith one connection.", "Ochrona zaczyna się\nod połączenia.", "Bescherming begint\nmet één verbinding."}},
    {"sideSubtitle", new [] {"Безпечне з'єднання.\nБез зайвих налаштувань.", "Безопасное соединение.\nБез лишних настроек.", "A secure connection.\nNo unnecessary setup.", "Bezpieczne połączenie.\nBez zbędnych ustawień.", "Veilige verbinding.\nZonder onnodige instellingen."}},
    {"languageStep", new [] {"КРОК 01/05 · МОВА", "ШАГ 01/05 · ЯЗЫК", "STEP 01/05 · LANGUAGE", "KROK 01/05 · JĘZYK", "STAP 01/05 · TAAL"}},
    {"languageTitle", new [] {"Оберіть мову встановлення", "Выберите язык установки", "Choose your installation language", "Wybierz język instalacji", "Kies de installatietaal"}},
    {"languageIntro", new [] {"Мова інсталятора не залежить від мови Windows або VPN-додатка.", "Язык установщика не зависит от языка Windows или VPN-приложения.", "The installer language can differ from Windows and the VPN app.", "Język instalatora nie zależy od języka Windows ani aplikacji VPN.", "De installatietaal kan afwijken van Windows en de VPN-app."}},
    {"languageSelect", new [] {"Мова / Language", "Язык / Language", "Language", "Język / Language", "Taal / Language"}},
    {"languageHint", new [] {"Мову застосунка можна змінити в налаштуваннях KlyxVPN.", "Язык приложения можно изменить в настройках KlyxVPN.", "You can change the app language in KlyxVPN settings.", "Język aplikacji można zmienić w ustawieniach KlyxVPN.", "Je kunt de app-taal wijzigen in KlyxVPN-instellingen."}},
    {"welcomeStep", new [] {"КРОК 02/05 · КОМПОНЕНТИ", "ШАГ 02/05 · КОМПОНЕНТЫ", "STEP 02/05 · COMPONENTS", "KROK 02/05 · SKŁADNIKI", "STAP 02/05 · ONDERDELEN"}},
    {"welcomeTitle", new [] {"Вітаємо в KlyxVPN", "Добро пожаловать в KlyxVPN", "Welcome to KlyxVPN", "Witamy w KlyxVPN", "Welkom bij KlyxVPN"}},
    {"welcomeIntro", new [] {"Встановимо застосунок та підготуємо захищене VPN-з'єднання.", "Установим приложение и подготовим защищённое VPN-соединение.", "We'll install the app and prepare a secure VPN connection.", "Zainstalujemy aplikację i przygotujemy bezpieczne połączenie VPN.", "We installeren de app en bereiden een veilige VPN-verbinding voor."}},
    {"componentsTitle", new [] {"Що буде встановлено", "Что будет установлено", "What will be installed", "Co zostanie zainstalowane", "Wat wordt geïnstalleerd"}},
    {"componentApp", new [] {"✓  KlyxVPN для Windows", "✓  KlyxVPN для Windows", "✓  KlyxVPN for Windows", "✓  KlyxVPN dla Windows", "✓  KlyxVPN voor Windows"}},
    {"componentWG", new [] {"✓  Офіційний WireGuard (якщо відсутній)", "✓  Официальный WireGuard (если отсутствует)", "✓  Official WireGuard (if missing)", "✓  Oficjalny WireGuard (jeśli brak)", "✓  Officiële WireGuard (indien nodig)"}},
    {"componentKeep", new [] {"✓  Збереження наявних VPN-профілів", "✓  Сохранение существующих VPN-профилей", "✓  Existing VPN profiles are preserved", "✓  Istniejące profile VPN zostaną zachowane", "✓  Bestaande VPN-profielen blijven behouden"}},
    {"shortcut", new [] {"Створити ярлик на робочому столі", "Создать ярлык на рабочем столе", "Create a desktop shortcut", "Utwórz skrót na pulpicie", "Snelkoppeling op bureaublad maken"}},
    {"launch", new [] {"Відкрити KlyxVPN після встановлення", "Запустить KlyxVPN после установки", "Launch KlyxVPN after installation", "Uruchom KlyxVPN po instalacji", "KlyxVPN starten na installatie"}},
    {"agreementStep", new [] {"КРОК 03/05 · ПРАВИЛА", "ШАГ 03/05 · ПРАВИЛА", "STEP 03/05 · TERMS", "KROK 03/05 · ZASADY", "STAP 03/05 · VOORWAARDEN"}},
    {"agreementTitle", new [] {"Правила встановлення", "Правила установки", "Installation terms", "Warunki instalacji", "Installatievoorwaarden"}},
    {"agreementIntro", new [] {"Ознайомтеся з правилами перед встановленням.", "Ознакомьтесь с правилами перед установкой.", "Please review the terms before installing.", "Zapoznaj się z zasadami przed instalacją.", "Lees de voorwaarden vóór de installatie."}},
    {"privacy", new [] {"Переглянути Політику конфіденційності ↗", "Открыть Политику конфиденциальности ↗", "Read the Privacy Policy ↗", "Przeczytaj Politykę prywatności ↗", "Lees het privacybeleid ↗"}},
    {"agree", new [] {"Я ознайомився(-лася) з правилами та погоджуюся з умовами встановлення KlyxVPN.", "Я ознакомился(-лась) с правилами и принимаю условия установки KlyxVPN.", "I have read and agree to the KlyxVPN installation terms.", "Przeczytałem(-am) i akceptuję warunki instalacji KlyxVPN.", "Ik heb de installatievoorwaarden van KlyxVPN gelezen en ga ermee akkoord."}},
    {"progressStep", new [] {"КРОК 04/05 · ВСТАНОВЛЕННЯ", "ШАГ 04/05 · УСТАНОВКА", "STEP 04/05 · INSTALLING", "KROK 04/05 · INSTALOWANIE", "STAP 04/05 · INSTALLEREN"}},
    {"progressTitle", new [] {"Встановлюємо KlyxVPN", "Устанавливаем KlyxVPN", "Installing KlyxVPN", "Instalowanie KlyxVPN", "KlyxVPN installeren"}},
    {"progressStatus", new [] {"Перевірка компонентів...", "Проверка компонентов...", "Checking components...", "Sprawdzanie składników...", "Onderdelen controleren..."}},
    {"progressActive", new [] {"Встановлюємо KlyxVPN і перевіряємо WireGuard...", "Устанавливаем KlyxVPN и проверяем WireGuard...", "Installing KlyxVPN and checking WireGuard...", "Instalowanie KlyxVPN i sprawdzanie WireGuard...", "KlyxVPN installeren en WireGuard controleren..."}},
    {"progressNote", new [] {"Не закривайте інсталятор до завершення.", "Не закрывайте установщик до завершения.", "Do not close the installer until it finishes.", "Nie zamykaj instalatora przed zakończeniem.", "Sluit het installatieprogramma niet voordat het klaar is."}},
    {"doneTitle", new [] {"KlyxVPN готовий!", "KlyxVPN готов!", "KlyxVPN is ready!", "KlyxVPN jest gotowy!", "KlyxVPN is klaar!"}},
    {"doneDescription", new [] {"Установку завершено. VPN-профілі та ключі збережено.", "Установка завершена. VPN-профили и ключи сохранены.", "Installation finished. VPN profiles and keys were preserved.", "Instalacja zakończona. Profile i klucze VPN zachowano.", "Installatie voltooid. VPN-profielen en sleutels zijn bewaard."}},
    {"doneHint", new [] {"Оберіть сервер і підключайтеся до VPN.", "Выберите сервер и подключайтесь к VPN.", "Choose a server and connect to VPN.", "Wybierz serwer i połącz się z VPN.", "Kies een server en maak verbinding met VPN."}},
    {"next", new [] {"Далі", "Далее", "Next", "Dalej", "Volgende"}},
    {"back", new [] {"Назад", "Назад", "Back", "Wstecz", "Terug"}},
    {"install", new [] {"Встановити KlyxVPN", "Установить KlyxVPN", "Install KlyxVPN", "Zainstaluj KlyxVPN", "KlyxVPN installeren"}},
    {"finish", new [] {"Завершити", "Завершить", "Finish", "Zakończ", "Voltooien"}},
    {"retry", new [] {"Спробувати знову", "Повторить", "Try again", "Spróbuj ponownie", "Opnieuw proberen"}},
    {"shortcutNo", new [] {"Ярлик на робочому столі не запитувався.", "Ярлык на рабочем столе не запрашивался.", "Desktop shortcut was not requested.", "Nie wybrano skrótu na pulpicie.", "Geen bureaubladsnelkoppeling gevraagd."}},
    {"shortcutUser", new [] {"✓ Ярлик створено й перевірено на робочому столі.", "✓ Ярлык создан и проверен на рабочем столе.", "✓ Desktop shortcut created and verified.", "✓ Skrót na pulpicie został utworzony i sprawdzony.", "✓ Bureaubladsnelkoppeling gemaakt en gecontroleerd."}},
    {"shortcutCommon", new [] {"✓ Ярлик перевірено на спільному робочому столі.", "✓ Ярлык проверен на общем рабочем столе.", "✓ Shared desktop shortcut verified.", "✓ Skrót na wspólnym pulpicie sprawdzony.", "✓ Gedeelde bureaubladsnelkoppeling gecontroleerd."}},
    {"shortcutFail", new [] {"⚠ VPN встановлено, але не вдалося створити ярлик: ", "⚠ VPN установлен, но не удалось создать ярлык: ", "⚠ VPN installed, but shortcut creation failed: ", "⚠ VPN zainstalowano, lecz nie udało się utworzyć skrótu: ", "⚠ VPN geïnstalleerd, maar snelkoppeling mislukt: "}},
    {"errorLaunch", new [] {"Не вдалося відкрити KlyxVPN:\n", "Не удалось запустить KlyxVPN:\n", "Could not launch KlyxVPN:\n", "Nie można uruchomić KlyxVPN:\n", "KlyxVPN kon niet starten:\n"}},
    {"errorTitle", new [] {"Помилка встановлення", "Ошибка установки", "Installation error", "Błąd instalacji", "Installatiefout"}},
    {"errorNotComplete", new [] {"KlyxVPN не встановлено повністю:\n", "KlyxVPN установлен не полностью:\n", "KlyxVPN was not fully installed:\n", "Nie udało się ukończyć instalacji KlyxVPN:\n", "KlyxVPN is niet volledig geïnstalleerd:\n"}},
    {"errorNoAdmin", new [] {"Для встановлення потрібні права адміністратора.", "Для установки нужны права администратора.", "Administrator privileges are required for installation.", "Do instalacji wymagane są uprawnienia administratora.", "Beheerdersrechten zijn vereist voor de installatie."}},
    {"errorTunnel", new [] {"Активне VPN-з'єднання KlyxVPN. Відключіть його перед оновленням; інсталятор не перерве VPN автоматично.", "VPN-подключение KlyxVPN активно. Отключите его перед обновлением; установщик не прервёт VPN автоматически.", "KlyxVPN is connected. Disconnect before updating; setup will not stop the VPN automatically.", "KlyxVPN jest połączony. Rozłącz VPN przed aktualizacją; instalator nie rozłączy go automatycznie.", "KlyxVPN is verbonden. Verbreek eerst de verbinding; de installer zal de VPN niet automatisch stoppen."}},
    {"errorOpenApp", new [] {"KlyxVPN уже відкритий. Закрити застосунок для оновлення? VPN-профілі залишаться без змін.", "KlyxVPN уже запущен. Закрыть приложение для обновления? VPN-профили сохранятся.", "KlyxVPN is running. Close it to update? Existing VPN profiles will be preserved.", "KlyxVPN działa. Zamknąć go do aktualizacji? Profile VPN zostaną zachowane.", "KlyxVPN draait nog. Sluiten voor de update? VPN-profielen blijven behouden."}},
    {"errorCloseApp", new [] {"Не вдалося закрити KlyxVPN: ", "Не удалось закрыть KlyxVPN: ", "Could not close KlyxVPN: ", "Nie udało się zamknąć KlyxVPN: ", "KlyxVPN kon niet sluiten: "}},
    {"errorRunning", new [] {"Помилка запуску інсталятора:\n", "Ошибка запуска установщика:\n", "Installer startup failed:\n", "Nie można uruchomić instalatora:\n", "Installatieprogramma kon niet starten:\n"}},
    {"errorProcess", new [] {"Системний інсталятор не запустився.", "Не удалось запустить системный установщик.", "The system installer failed to start.", "Nie można uruchomić instalatora systemowego.", "De systeeminstaller kon niet starten."}},
    {"errorProcessCode", new [] {"Помилка системного інсталятора, код ", "Ошибка системного установщика, код ", "System installer returned code ", "Instalator systemowy zwrócił kod ", "Systeeminstaller gaf foutcode "}},
    {"errorWrongVersion", new [] {"Невірна версія встановленого KlyxVPN: ", "Неверная версия установленного KlyxVPN: ", "Unexpected installed KlyxVPN version: ", "Nieoczekiwana wersja KlyxVPN: ", "Onverwachte geïnstalleerde KlyxVPN-versie: "}},
    {"errorNoExe", new [] {"KlyxVPN не знайдено після встановлення.", "KlyxVPN не найден после установки.", "KlyxVPN executable not found after installation.", "Nie znaleziono KlyxVPN po instalacji.", "KlyxVPN niet gevonden na installatie."}},
    {"errorShortcutMissing", new [] {"Ярлик не створено.", "Ярлык не создан.", "Desktop shortcut was not created.", "Nie utworzono skrótu.", "Er is geen snelkoppeling gemaakt."}},
    {"errorShell", new [] {"Windows Shell недоступний.", "Windows Shell недоступен.", "Windows Shell is unavailable.", "Powłoka Windows jest niedostępna.", "Windows Shell is niet beschikbaar."}},
    {"errorComponents", new [] {"Помилка перевірки WireGuard: ", "Ошибка проверки WireGuard: ", "Could not inspect WireGuard: ", "Nie można sprawdzić WireGuard: ", "WireGuard kan niet worden gecontroleerd: "}},
    {"errorNotFinished", new [] {"Встановлення не завершено.", "Установка не завершена.", "Installation did not finish.", "Instalacja nie została ukończona.", "De installatie is niet voltooid."}},
    {"errorUnknown", new [] {"Невідомо", "Неизвестно", "Unknown", "Nieznana", "Onbekend"}},
    {"version", new [] {"KlyxVPN • Windows x64", "KlyxVPN • Windows x64", "KlyxVPN • Windows x64", "KlyxVPN • Windows x64", "KlyxVPN • Windows x64"}},
    {"errorBeforeConsent", new [] {"Підтвердіть згоду з правилами встановлення.", "Подтвердите согласие с правилами установки.", "Please accept the installation terms first.", "Najpierw zaakceptuj warunki instalacji.", "Accepteer eerst de installatievoorwaarden."}},
  };
  private static readonly Dictionary<string, string[]> Clauses = new Dictionary<string, string[]>
  {
    {"uk", new [] {"УМОВИ ВСТАНОВЛЕННЯ ТА ВИКОРИСТАННЯ KlyxVPN", "1. KlyxVPN — клієнт VPN для Windows. Для створення тунелю застосунок використовує WireGuard. Під час встановлення може бути додано офіційний WireGuard, якщо його ще немає.", "2. Встановлення потребує прав адміністратора. Програма змінює мережеві налаштування під час підключення VPN. Підключення виконується лише за вашою командою.", "3. Інсталятор намагається зберегти наявні профілі й ключі. Створення ярлика та запуск після встановлення можна вимкнути.", "4. Для роботи потрібні інтернет, обліковий запис KlyxVPN та чинний доступ згідно з вашим тарифом. Доступність і швидкість залежатимуть від сервера та мережі.", "5. Використовуйте VPN з дотриманням законодавства та прав інших осіб. Не використовуйте сервіс для атак або незаконних дій.", "6. Ви можете скасувати встановлення до початку копіювання файлів та видалити програму через засоби Windows. Видалення програми не видаляє обліковий запис.", "7. Перед використанням ознайомтеся з Політикою конфіденційності: https://klyx.life/privacy.html."}},
    {"ru", new [] {"УСЛОВИЯ УСТАНОВКИ И ИСПОЛЬЗОВАНИЯ KlyxVPN", "1. KlyxVPN — VPN-клиент для Windows. Для создания туннеля приложение использует WireGuard. При установке может быть добавлен официальный WireGuard, если он отсутствует.", "2. Для установки необходимы права администратора. Приложение изменяет сетевые настройки при подключении VPN. Подключение выполняется только по вашей команде.", "3. Установщик старается сохранить существующие профили и ключи. Создание ярлыка и запуск после установки можно отключить.", "4. Для работы нужны интернет, аккаунт KlyxVPN и действующий доступ по вашему тарифу. Доступность и скорость зависят от сервера и сети.", "5. Соблюдайте законы и права других лиц. Не используйте VPN для атак или противоправных действий.", "6. До начала копирования файлов установку можно отменить. Приложение можно удалить через Windows. Удаление приложения не удаляет аккаунт.", "7. Перед использованием ознакомьтесь с Политикой конфиденциальности: https://klyx.life/privacy.html."}},
    {"en", new [] {"KlyxVPN INSTALLATION AND USAGE TERMS", "1. KlyxVPN is a VPN client for Windows that uses WireGuard to create a VPN tunnel. The official WireGuard client may be installed if it is missing.", "2. Administrator rights are required. The app changes network settings when connecting to VPN. VPN connects only when you request it.", "3. Setup aims to preserve existing VPN profiles and keys. Creating a shortcut and launching the app after installation are optional.", "4. Using the service requires internet access, a KlyxVPN account, and access under your plan. Availability and speed depend on the server and your network.", "5. Use the VPN in compliance with applicable law and the rights of others. Do not use it for attacks or unlawful activity.", "6. You can cancel setup before file installation begins and uninstall the app using Windows. Uninstalling does not delete your account.", "7. Please review the Privacy Policy before use: https://klyx.life/privacy.html."}},
    {"pl", new [] {"WARUNKI INSTALACJI I KORZYSTANIA Z KlyxVPN", "1. KlyxVPN to klient VPN dla Windows korzystający z WireGuard. Oficjalny WireGuard może zostać zainstalowany, jeśli go brakuje.", "2. Instalacja wymaga uprawnień administratora. Aplikacja zmienia ustawienia sieci podczas łączenia z VPN. Połączenie następuje tylko na Twoje żądanie.", "3. Instalator stara się zachować istniejące profile i klucze VPN. Utworzenie skrótu i uruchomienie aplikacji po instalacji są opcjonalne.", "4. Wymagane są internet, konto KlyxVPN i ważny dostęp zgodny z planem. Dostępność i prędkość zależą od serwera i sieci.", "5. Korzystaj z VPN zgodnie z prawem oraz prawami innych osób. Nie używaj go do ataków ani działań niezgodnych z prawem.", "6. Instalację można anulować przed kopiowaniem plików; aplikację można odinstalować w Windows. Odinstalowanie nie usuwa konta.", "7. Zapoznaj się z Polityką prywatności: https://klyx.life/privacy.html."}},
    {"nl", new [] {"KlyxVPN INSTALLATIE- EN GEBRUIKSVOORWAARDEN", "1. KlyxVPN is een VPN-client voor Windows die WireGuard gebruikt. De officiële WireGuard-client kan worden geïnstalleerd als die ontbreekt.", "2. Beheerdersrechten zijn vereist. De app wijzigt netwerkinstellingen bij het verbinden met VPN. Er wordt alleen op jouw verzoek verbinding gemaakt.", "3. De installatie probeert bestaande VPN-profielen en sleutels te behouden. Een snelkoppeling en automatisch starten na installatie zijn optioneel.", "4. Je hebt internet, een KlyxVPN-account en geldige toegang volgens je abonnement nodig. Beschikbaarheid en snelheid hangen af van de server en het netwerk.", "5. Gebruik de VPN volgens de toepasselijke wetgeving en respecteer de rechten van anderen. Gebruik de dienst niet voor aanvallen of illegale activiteiten.", "6. Je kunt de installatie annuleren voordat bestanden worden geïnstalleerd en de app via Windows verwijderen. Verwijderen sluit je account niet.", "7. Lees vóór gebruik het privacybeleid: https://klyx.life/privacy.html."}},
  };
  public static string Normalize(string language)
  {
    foreach (var code in Codes)
      if (String.Equals(code, language, StringComparison.OrdinalIgnoreCase)) return code;
    return "en";
  }
  private static int Index(string language)
  {
    var normalized = Normalize(language);
    for (int i = 0; i < Codes.Length; ++i)
      if (Codes[i] == normalized) return i;
    return 2;
  }
  public static string Get(string language, string key)
  {
    string[] values;
    if (!Labels.TryGetValue(key, out values)) throw new ArgumentException("Missing localized installer string: " + key);
    return values[Index(language)];
  }
  public static string Rules(string language)
  {
    return String.Join(Environment.NewLine + Environment.NewLine, Clauses[Normalize(language)]);
  }
}
