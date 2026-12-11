// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// KlyxVPN-owned localization, kept independent of third-party VPN source code.
class LanguageSettings {
  static const languages = <String>['system', 'uk', 'en', 'ru', 'pl', 'nl'];
  static const supported = <Locale>[
    Locale('en'),
    Locale('uk'),
    Locale('ru'),
    Locale('pl'),
    Locale('nl'),
  ];
  static final selected = ValueNotifier<String>('system');
  static const _key = 'klyx.locale.v1';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key) ?? 'system';
    selected.value = languages.contains(saved) ? saved : 'system';
  }

  static Future<void> setLanguage(String code) async {
    if (!languages.contains(code)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    selected.value = code;
  }

  static Locale? get locale =>
      selected.value == 'system' ? null : Locale(selected.value);

  static String translate(Locale locale, String value) {
    if (locale.languageCode == 'uk') return value;
    final countMatch = RegExp(r'^Доступно: ([0-9]+)$').firstMatch(value);
    if (countMatch != null) {
      final countLabel =
          _strings[locale.languageCode]?['Доступно'] ?? 'Available';
      return '$countLabel: ${countMatch.group(1)}';
    }
    const strings = _strings;
    final lang = strings[locale.languageCode] ?? strings['en']!;
    return lang[value] ?? strings['en']![value] ?? value;
  }
}

const Map<String, Map<String, String>> _strings = {
  "en": {
    "Оберіть доступний тариф для підключення VPN.":
        "Choose an available plan to connect to VPN.",
    "Обрати тариф": "Choose plan",
    "Перейти до оплати": "Continue to payment",
    "Створи акаунт KlyxVPN": "Create a KlyxVPN account",
    "Дійсний до": "Valid until",
    "Ключ пристрою вже зареєстрований в іншому акаунті.":
        "This device key is already registered to another account.",
    "Досягнуто ліміту пристроїв тарифу.": "Device limit reached.",
    "Не вдалося перевірити акаунт.": "Could not verify the account.",
    "Безкоштовний тариф недоступний при активній підписці.":
        "Free plan unavailable with an active subscription.",
    "VPN: handshake не підтверджено. Перепідключіться вручну.":
        "VPN: handshake not confirmed. Reconnect manually.",
    "Оновлення KlyxVPN": "KlyxVPN updates",
    "Перевірити оновлення": "Check for updates",
    "У каналі Beta ще немає опублікованої збірки.": "No build has been published to the Beta channel yet.",
    "Канал не повідомив версію релізу.": "The update channel did not provide a release version.",
    "Доступна нова збірка KlyxVPN.": "A new KlyxVPN build is available.",
    "У вас актуальна збірка KlyxVPN.": "KlyxVPN is up to date.",
    "Завантажити оновлення": "Download update",
    "Не вдалося відкрити посилання на оновлення.": "Could not open the update link.",
    "Посилання на інсталятор ще недоступне.": "The installer link is not available yet.",
    "Оновлення перевіряються вручну. Автоматичне встановлення вимкнено.":
        "Updates are checked manually. Automatic installation is disabled.",
    "Не вдалося перевірити канал оновлень.":
        "Unable to check the update channel.",
    "Реліз зареєстровано. Потрібна перевірка видавця.":
        "Release registered. Publisher verification required.",
    "Керований канал Beta ще не опубліковано.":
        "The managed Beta channel is not published yet.",
    "Технічне обслуговування": "Maintenance",

    "СТАН VPN НЕВІДОМИЙ": "VPN STATUS UNKNOWN",
    "Kill Switch: захист під час роботи тунелю; після зупинки служби не гарантований.": "Kill Switch: protection while the tunnel is running; not guaranteed after service shutdown.",
    "Тема оформлення": "Appearance",
    "Світла": "Light",
    "Темна": "Dark",
    "Відмінна": "Excellent",
    "Хороша": "Good",
    "Задовільна": "Fair",
    "Слабка": "Poor",
    "Невідома": "Unknown",
    "Оцінка за затримкою до сервера": "Estimated from server latency",
    "30 днів VPN безкоштовно": "30 days of free VPN",
    "Створи акаунт за email за кілька кроків":
        "Create your account with email in a few steps",
    "Реєстрація": "Sign up",
    "Один раз на акаунт": "Once per account",
    "Активувати безкоштовно": "Activate for free",
    "Активуй 30 днів VPN безкоштовно або обери платний тариф.":
        "Activate 30 days of VPN for free or choose a paid plan.",
    "Безкоштовний тариф активується одразу. Для платних тарифів потрібне підтвердження оплати в білінгу.": "The free plan activates immediately. Paid plans require payment confirmation in billing.",
    "Тарифи": "Plans",
    "Оберіть тариф і перевіряйте термін дії своєї підписки":
        "Choose a plan and view your subscription expiry",
    "Тариф активний": "Plan active",
    "VPN потребує активного тарифу": "VPN requires an active plan",
    "Реєстрація безкоштовна. VPN-доступ відкривається після підтвердженої оплати.":
        "Registration is free. VPN access starts after payment is confirmed.",
    "Оновити тарифи": "Refresh plans",
    "Тарифи ще не налаштовані у білінгу.":
        "No plans have been configured in billing yet.",
    "Онлайн-оплату ще не підключено. Рахунок не означає оплату. VPN відкриється тільки після підтвердження платежу в білінгу.": "Online payment is not connected yet. An invoice is not payment. VPN becomes available only after payment confirmation.",
    "Поточний тариф": "Current plan",
    "Створити рахунок": "Create invoice",
    "Рахунок готовий. Завершіть оплату в браузері та оновіть підписку.": "Invoice ready. Complete payment in your browser and refresh the subscription.",
    "Не вдалося відкрити оплату.": "Could not open payment.",
    "Зареєструватися": "Sign up",
    "днів": "days",
    "До": "Up to",
    "пристроїв": "devices",
    "Мбіт/с": "Mbps",
    "Реєстрація KlyxVPN": "KlyxVPN registration",
    "Вкажи email і придумай пароль. Система автоматично присвоїть тобі особистий ID клієнта.": "Enter your email and set a password. Your client ID will be generated automatically.",
    "Пароль (від 12 символів)": "Password (at least 12 characters)",
    "Повтори пароль": "Repeat password",
    "Введи коректну електронну пошту": "Enter a valid email address",
    "Пароль має містити 12–128 символів": "Password must be 12–128 characters",
    "Паролі не збігаються": "Passwords do not match",
    "Акаунт активується автоматично. VPN-доступ потребує оплаченого тарифу. Підтвердження email та відновлення пароля ще налаштовуються.": "Your account activates automatically. VPN access needs a paid plan. Email verification and password recovery are not available yet.",
    "Створити акаунт": "Create account",
    "Акаунт створено": "Account created",
    "Копіювати ID": "Copy ID",
    "Перейти до тарифів": "View plans",
    "Email або ID клієнта": "Email or client ID",
    "ID клієнта": "Client ID",
    "Зареєструватися за email": "Register with email",
    "Реєстрація за email": "Email registration",
    "Не вдалося завантажити тарифи із білінгу.":
        "Could not load plans from billing.",
    "VPN потребує оплаченого тарифу": "VPN requires a paid plan",
    "Код профілю в білінгу:": "Billing profile code:",
    "Профіль очікує активації": "Profile awaiting activation",
    "Перевірити активацію": "Check activation",
    "Профіль збережено. Адміністратор має схвалити його в білінгу або перевірити обмеження доступу. Повторна перевірка не створює новий акаунт.": "Your profile is saved. An administrator must approve it in billing or review the access restriction. Checking again will not create another account.",
    "Профіль очікує схвалення або вимкнений адміністратором.":
        "Profile awaiting approval or disabled by an administrator.",
    "Акаунт очікує схвалення або вимкнений адміністратором.":
        "Account awaiting approval or disabled by an administrator.",
    "Доступ до акаунта обмежений адміністратором.":
        "Account access is restricted by an administrator.",
    "Акаунт заблоковано адміністратором.":
        "Account blocked by an administrator.",
    "Запустити від адміністратора": "Run as administrator",
    "Запустити від адміністратора?": "Run KlyxVPN as administrator?",
    "Перезапустити": "Restart",
    "Для створення VPN-тунелю WireGuard Windows потрібне підтвердження адміністратора (UAC). Після підтвердження KlyxVPN перезапуститься. Якщо використовується інший обліковий запис Windows, може знадобитися повторний вхід у KlyxVPN.": "Windows needs administrator approval (UAC) to create a WireGuard tunnel. After confirmation, KlyxVPN will restart. If you use another Windows account, you may need to sign in again.",
    "Не вдалося запустити KlyxVPN від адміністратора. Перевір запит Windows UAC або запусти ярлик від адміністратора.": "Could not restart KlyxVPN as administrator. Check the Windows UAC prompt or run its shortcut as administrator.",
    "Для підключення адміністратор має розблокувати акаунт у панелі KlyxVPN.": "An administrator must unlock this account in the KlyxVPN panel before you can connect.",
    "Не вдалося встановити WireGuard автоматично. Скористайся офіційним інсталятором на wireguard.com/install та натисни повторну перевірку.": "Automatic WireGuard installation failed. Use the official installer at wireguard.com/install and check again.",
    "KlyxVPN використовує офіційний WireGuard для створення VPN-тунелю. Windows запросить дозвіл адміністратора (UAC). Буде встановлено пакет WireGuard.WireGuard через Windows Package Manager. Це не підключить VPN автоматично.": "KlyxVPN uses official WireGuard for VPN tunnels. Windows will request administrator permission (UAC). Windows Package Manager will install WireGuard.WireGuard. This does not automatically connect the VPN.",
    "Доступно": "Available",
    "Вийти з програми": "Quit application",
    "Відкрити KlyxVPN": "Open KlyxVPN",
    "Не вдалося перевірити затримку серверів.":
        "Could not check server latency.",
    "Не вдалося виміряти затримку серверів. Обери сервер вручну.":
        "Could not measure server latency. Choose a server manually.",
    "Kill Switch ще не реалізований.": "Kill Switch is not implemented yet.",
    "Відновлювати VPN лише після вашого підключення, поки KlyxVPN працює.":
        "Reconnect only after you connect, while KlyxVPN is running.",
    "Автоматичне перепідключення": "Automatic reconnection",
    "Як у системі": "System default",
    "Автоматично визначається за мовою Windows": "Use your Windows language",
    "Мова інтерфейсу": "Interface language",
    "Підключення": "Connection",
    "VPN-локації": "VPN locations",
    "Мій акаунт": "My account",
    "Налаштування": "Settings",
    "Про версію": "About",
    "Захищене підключення": "Secure connection",
    "Твій VPN — безпека, приватність та свобода в інтернеті":
        "Your VPN — security, privacy and freedom online",
    "VPN ВІДКЛЮЧЕНО": "VPN DISCONNECTED",
    "VPN ПІДКЛЮЧЕНО": "VPN CONNECTED",
    "ОЧІКУЄМО HANDSHAKE": "WAITING FOR HANDSHAKE",
    "Підключити": "Connect",
    "Відключити": "Disconnect",
    "Зачекайте...": "Please wait...",
    "Стан системи": "System status",
    "Поточне з’єднання": "Current connection",
    "VPN-служба": "VPN service",
    "WireGuard для Windows": "WireGuard for Windows",
    "WireGuard встановлено": "WireGuard installed",
    "Встановлено": "Installed",
    "Відсутній": "Missing",
    "Вимкнена": "Stopped",
    "Запущена": "Running",
    "Працює": "Running",
    "Підтверджено": "Verified",
    "Не підтверджено": "Not verified",
    "Очікування": "Waiting",
    "Перевіряється": "Verifying",
    "Захищено": "Secured",
    "Відключено": "Disconnected",
    "Статус": "Status",
    "VPN IP-адреса": "VPN IP address",
    "Вхідний трафік": "Downloaded",
    "Вихідний трафік": "Uploaded",
    "Час з’єднання": "Connection time",
    "Завантаження": "Download speed",
    "Віддача": "Upload speed",
    "Автовибір": "Automatic selection",
    "Увійдіть для вибору сервера": "Sign in to choose a server",
    "Сервери відсутні": "No servers available",
    "Увійдіть до KlyxVPN, щоб вибрати сервер":
        "Sign in to KlyxVPN to choose a server",
    "Увійти": "Sign in",
    "Увійти в акаунт": "Sign in",
    "Увійти в KlyxVPN": "Sign in to KlyxVPN",
    "Створити профіль": "Create profile",
    "Створити профіль пристрою": "Create device profile",
    "Електронна пошта": "Email",
    "Пароль": "Password",
    "Скасувати": "Cancel",
    "Закрити": "Close",
    "Потрібен вхід у KlyxVPN": "KlyxVPN sign-in required",
    "Увійдіть, щоб керувати своїми VPN-серверами":
        "Sign in to manage your VPN servers",
    "Авторизуйтесь, щоб завантажити список локацій.":
        "Sign in to load available locations.",
    "Оберіть сервер зі списку доступних для вашого акаунта":
        "Choose a server available to your account",
    "Доступних VPN-серверів поки немає": "No VPN servers available yet",
    "Оновіть перелік або перевірте доступ до серверів у білінгу.":
        "Refresh or check your server access in billing.",
    "Оновити": "Refresh",
    "Оновити сервери": "Refresh servers",
    "Доступ до серверів і керування обліковим записом":
        "Server access and account management",
    "Акаунт підключено": "Account connected",
    "Оновити профіль": "Refresh profile",
    "Вийти": "Sign out",
    "Перед виходом відключіть VPN.": "Disconnect VPN before signing out.",
    "Пошта": "Email",
    "Логін": "Username",
    "Профіль завантажується або сервер не надав дані.":
        "Profile is loading or server provided no details.",
    "Увійдіть у наявний акаунт або створіть профіль пристрою.":
        "Sign in or create a device profile.",
    "Стан VPN-компонентів та інструменти діагностики":
        "VPN components and diagnostic tools",
    "Стан комп’ютера": "Computer status",
    "Адміністратор": "Administrator",
    "Доступний": "Available",
    "Недоступний": "Unavailable",
    "Не встановлено": "Not installed",
    "Потрібні права адміністратора": "Administrator rights required",
    "Доступ адміністратора: так": "Administrator access: yes",
    "Перевірити систему": "Check system",
    "Повторити перевірку": "Check again",
    "Системні дії": "System actions",
    "Для роботи VPN потрібні офіційний WireGuard і права адміністратора.": "The official WireGuard and administrator rights are required for VPN operation.",
    "Встановити WireGuard": "Install WireGuard",
    "Заплановано": "Planned",
    "Kill Switch та автоматичне перепідключення ще не реалізовані.":
        "Kill Switch and automatic reconnection are not implemented yet.",
    "Інформація про поточну збірку та VPN-компоненти":
        "Information about the current build and VPN components",
    "Про KlyxVPN": "About KlyxVPN",
    "Окрема тестова Windows-версія VPN-клієнта з компактним Flat UI.":
        "Separate test Windows VPN client with compact Flat UI.",
    "Відомості про застосунок": "Application details",
    "Версія": "Version",
    "Платформа": "Platform",
    "VPN-ядро": "VPN engine",
    "VPN-тестування": "VPN testing",
    "Підключення ще не підтверджено": "Connection not yet verified",
    "Відкрити сайт": "Open website",
    "Сайт WireGuard": "WireGuard website",
    "Автоматична перевірка оновлень ще не налаштована.":
        "Automatic update checking is not configured yet.",
    "Встановити WireGuard для Windows?": "Install WireGuard for Windows?",
    "Встановити": "Install",
    "WireGuard встановлено. Перевір стан системи та права адміністратора.": "WireGuard installed. Check system status and administrator permissions.",
    "Автоматичне встановлення WireGuard не завершилось.":
        "Automatic WireGuard installation did not finish.",
    "Офіційний сайт": "Official website",
    "Підтверджений статус VPN — лише після handshake.":
        "VPN status is confirmed only after a handshake.",
    "Польща": "Poland",
    "Нідерланди": "Netherlands",
    "США": "United States",
    "Пристрій зник після прив’язки до VPN-сервера.":
        "Device was not found after VPN enrollment.",
    "VPN API не зареєстрував цей комп’ютер.":
        "VPN API did not register this computer.",
    "Сервер не видав VPN IP для цього пристрою.":
        "Server did not assign a VPN IP to this device.",
    "Вибери VPN-сервер.": "Choose a VPN server.",
    "Не вдалося відновити VPN-сеанс.": "Could not restore the VPN session.",
    "Не вдалося виконати операцію. Перевір WireGuard та мережу.":
        "Operation failed. Check WireGuard and the network.",
    "Не вдалося відкрити сайт KlyxVPN.": "Could not open the KlyxVPN website.",
    "Не вдалося відкрити сторінку встановлення WireGuard.":
        "Could not open the WireGuard installer webpage.",
    "Встановлення перервано або Windows Package Manager повернув помилку.": "Installation was cancelled or Windows Package Manager reported an error.",
  },
  "ru": {
    "Оберіть доступний тариф для підключення VPN.":
        "Выберите доступный тариф для подключения VPN.",
    "Обрати тариф": "Выбрать тариф",
    "Перейти до оплати": "Перейти к оплате",
    "Створи акаунт KlyxVPN": "Создайте аккаунт KlyxVPN",
    "Дійсний до": "Действует до",
    "Ключ пристрою вже зареєстрований в іншому акаунті.":
        "Ключ устройства уже зарегистрирован в другом аккаунте.",
    "Досягнуто ліміту пристроїв тарифу.": "Достигнут лимит устройств тарифа.",
    "Не вдалося перевірити акаунт.": "Не удалось проверить аккаунт.",
    "Безкоштовний тариф недоступний при активній підписці.":
        "Бесплатный тариф недоступен при активной подписке.",
    "Недоступно": "Недоступно",
    "VPN: handshake не підтверджено. Перепідключіться вручну.":
        "VPN: handshake не подтвержден. Переподключитесь вручную.",
    "Оновлення KlyxVPN": "Обновления KlyxVPN",
    "Перевірити оновлення": "Проверить обновления",
    "У каналі Beta ще немає опублікованої збірки.": "В канале Beta пока нет опубликованной сборки.",
    "Канал не повідомив версію релізу.": "Канал обновлений не сообщил версию выпуска.",
    "Доступна нова збірка KlyxVPN.": "Доступна новая сборка KlyxVPN.",
    "У вас актуальна збірка KlyxVPN.": "У вас актуальная сборка KlyxVPN.",
    "Завантажити оновлення": "Скачать обновление",
    "Не вдалося відкрити посилання на оновлення.": "Не удалось открыть ссылку на обновление.",
    "Посилання на інсталятор ще недоступне.": "Ссылка на установщик пока недоступна.",
    "Оновлення перевіряються вручну. Автоматичне встановлення вимкнено.":
        "Обновления проверяются вручную. Автоматическая установка отключена.",
    "Не вдалося перевірити канал оновлень.":
        "Не удалось проверить канал обновлений.",
    "Реліз зареєстровано. Потрібна перевірка видавця.":
        "Релиз зарегистрирован. Требуется проверка издателя.",
    "Керований канал Beta ще не опубліковано.":
        "Управляемый канал Beta ещё не опубликован.",
    "Технічне обслуговування": "Техническое обслуживание",

    "СТАН VPN НЕВІДОМИЙ": "СТАТУС VPN НЕИЗВЕСТЕН",
    "Kill Switch: захист під час роботи тунелю; після зупинки служби не гарантований.": "Kill Switch: защита при работающем туннеле; после остановки службы не гарантируется.",
    "Тема оформлення": "Тема оформления",
    "Світла": "Светлая",
    "Темна": "Тёмная",
    "Відмінна": "Отличная",
    "Хороша": "Хорошая",
    "Задовільна": "Средняя",
    "Слабка": "Слабая",
    "Невідома": "Неизвестна",
    "Оцінка за затримкою до сервера": "Оценка по задержке до сервера",
    "30 днів VPN безкоштовно": "30 дней VPN бесплатно",
    "Створи акаунт за email за кілька кроків":
        "Создайте аккаунт по email за пару шагов",
    "Реєстрація": "Регистрация",
    "Один раз на акаунт": "Один раз на аккаунт",
    "Активувати безкоштовно": "Активировать бесплатно",
    "Активуй 30 днів VPN безкоштовно або обери платний тариф.":
        "Активируй VPN на 30 дней бесплатно или выбери платный тариф.",
    "Безкоштовний тариф активується одразу. Для платних тарифів потрібне підтвердження оплати в білінгу.": "Бесплатный тариф активируется сразу. Для платных тарифов необходимо подтверждение оплаты в биллинге.",
    "Тарифи": "Тарифы",
    "Оберіть тариф і перевіряйте термін дії своєї підписки":
        "Выберите тариф и проверьте срок действия подписки",
    "Тариф активний": "Тариф активен",
    "VPN потребує активного тарифу": "Для VPN нужен активный тариф",
    "Реєстрація безкоштовна. VPN-доступ відкривається після підтвердженої оплати.":
        "Регистрация бесплатная. VPN откроется после подтверждённой оплаты.",
    "Оновити тарифи": "Обновить тарифы",
    "Тарифи ще не налаштовані у білінгу.":
        "Тарифы пока не настроены в биллинге.",
    "Онлайн-оплату ще не підключено. Рахунок не означає оплату. VPN відкриється тільки після підтвердження платежу в білінгу.": "Онлайн-оплата ещё не подключена. Счёт не означает оплату. VPN станет доступен после подтверждения платежа.",
    "Поточний тариф": "Текущий тариф",
    "Створити рахунок": "Создать счёт",
    "Рахунок готовий. Завершіть оплату в браузері та оновіть підписку.":
        "Счёт готов. Завершите оплату в браузере и обновите подписку.",
    "Не вдалося відкрити оплату.": "Не удалось открыть оплату.",
    "Зареєструватися": "Зарегистрироваться",
    "днів": "дней",
    "До": "До",
    "пристроїв": "устройств",
    "Мбіт/с": "Мбит/с",
    "Реєстрація KlyxVPN": "Регистрация KlyxVPN",
    "Вкажи email і придумай пароль. Система автоматично присвоїть тобі особистий ID клієнта.": "Укажите email и придумайте пароль. Система автоматически выдаст ID клиента.",
    "Пароль (від 12 символів)": "Пароль (от 12 символов)",
    "Повтори пароль": "Повторите пароль",
    "Введи коректну електронну пошту": "Введите корректный email",
    "Пароль має містити 12–128 символів":
        "Пароль должен содержать 12–128 символов",
    "Паролі не збігаються": "Пароли не совпадают",
    "Акаунт активується автоматично. VPN-доступ потребує оплаченого тарифу. Підтвердження email та відновлення пароля ще налаштовуються.": "Аккаунт активируется автоматически. Для VPN нужен оплаченный тариф. Подтверждение почты и восстановление пароля пока недоступны.",
    "Створити акаунт": "Создать аккаунт",
    "Акаунт створено": "Аккаунт создан",
    "Копіювати ID": "Скопировать ID",
    "Перейти до тарифів": "Перейти к тарифам",
    "Email або ID клієнта": "Email или ID клиента",
    "ID клієнта": "ID клиента",
    "Зареєструватися за email": "Регистрация по email",
    "Реєстрація за email": "Регистрация по email",
    "Не вдалося завантажити тарифи із білінгу.":
        "Не удалось загрузить тарифы из биллинга.",
    "VPN потребує оплаченого тарифу": "Для VPN нужен оплаченный тариф",
    "Код профілю в білінгу:": "Код профиля в биллинге:",
    "Профіль очікує активації": "Профиль ожидает активации",
    "Перевірити активацію": "Проверить активацию",
    "Профіль збережено. Адміністратор має схвалити його в білінгу або перевірити обмеження доступу. Повторна перевірка не створює новий акаунт.": "Профиль сохранён. Администратор должен одобрить его в биллинге или проверить ограничение доступа. Повторная проверка не создаёт новый аккаунт.",
    "Профіль очікує схвалення або вимкнений адміністратором.":
        "Профиль ожидает одобрения или отключён администратором.",
    "Акаунт очікує схвалення або вимкнений адміністратором.":
        "Аккаунт ожидает одобрения или отключён администратором.",
    "Доступ до акаунта обмежений адміністратором.":
        "Доступ к аккаунту ограничен администратором.",
    "Акаунт заблоковано адміністратором.":
        "Аккаунт заблокирован администратором.",
    "Запустити від адміністратора": "Запустить от администратора",
    "Запустити від адміністратора?": "Запустить KlyxVPN от администратора?",
    "Перезапустити": "Перезапустить",
    "Для створення VPN-тунелю WireGuard Windows потрібне підтвердження адміністратора (UAC). Після підтвердження KlyxVPN перезапуститься. Якщо використовується інший обліковий запис Windows, може знадобитися повторний вхід у KlyxVPN.": "Для создания WireGuard-туннеля Windows запросит права администратора (UAC). После подтверждения KlyxVPN перезапустится. Если используется другая учётная запись Windows, потребуется снова войти в KlyxVPN.",
    "Не вдалося запустити KlyxVPN від адміністратора. Перевір запит Windows UAC або запусти ярлик від адміністратора.": "Не удалось запустить KlyxVPN от администратора. Проверьте запрос UAC или запустите ярлык от администратора.",
    "Для підключення адміністратор має розблокувати акаунт у панелі KlyxVPN.": "Для подключения администратор должен разблокировать аккаунт в панели KlyxVPN.",
    "Не вдалося встановити WireGuard автоматично. Скористайся офіційним інсталятором на wireguard.com/install та натисни повторну перевірку.": "Автоматическая установка WireGuard не удалась. Используйте официальный установщик с wireguard.com/install и повторите проверку.",
    "KlyxVPN використовує офіційний WireGuard для створення VPN-тунелю. Windows запросить дозвіл адміністратора (UAC). Буде встановлено пакет WireGuard.WireGuard через Windows Package Manager. Це не підключить VPN автоматично.": "KlyxVPN использует официальный WireGuard. Windows запросит права администратора (UAC). Windows Package Manager установит WireGuard.WireGuard. Это не включает VPN автоматически.",
    "Доступно": "Доступно",
    "Вийти з програми": "Выйти из программы",
    "Відкрити KlyxVPN": "Открыть KlyxVPN",
    "Не вдалося перевірити затримку серверів.":
        "Не удалось проверить задержку серверов.",
    "Не вдалося виміряти затримку серверів. Обери сервер вручну.":
        "Не удалось измерить задержку. Выберите сервер вручную.",
    "Kill Switch ще не реалізований.": "Kill Switch пока не реализован.",
    "Відновлювати VPN лише після вашого підключення, поки KlyxVPN працює.":
        "Восстанавливать VPN после ручного подключения, пока KlyxVPN запущен.",
    "Автоматичне перепідключення": "Автопереподключение",
    "Як у системі": "Как в системе",
    "Автоматично визначається за мовою Windows": "По умолчанию — язык Windows",
    "Мова інтерфейсу": "Язык интерфейса",
    "Підключення": "Подключение",
    "VPN-локації": "VPN-локации",
    "Мій акаунт": "Мой аккаунт",
    "Налаштування": "Настройки",
    "Про версію": "О версии",
    "Захищене підключення": "Защищённое подключение",
    "Твій VPN — безпека, приватність та свобода в інтернеті":
        "Твой VPN — безопасность, конфиденциальность и свобода в сети",
    "VPN ВІДКЛЮЧЕНО": "VPN ОТКЛЮЧЁН",
    "VPN ПІДКЛЮЧЕНО": "VPN ПОДКЛЮЧЁН",
    "ОЧІКУЄМО HANDSHAKE": "ОЖИДАНИЕ HANDSHAKE",
    "Підключити": "Подключить",
    "Відключити": "Отключить",
    "Зачекайте...": "Подождите...",
    "Стан системи": "Состояние системы",
    "Поточне з’єднання": "Текущее соединение",
    "VPN-служба": "Служба VPN",
    "WireGuard для Windows": "WireGuard для Windows",
    "WireGuard встановлено": "WireGuard установлен",
    "Встановлено": "Установлен",
    "Відсутній": "Отсутствует",
    "Вимкнена": "Отключена",
    "Запущена": "Запущена",
    "Працює": "Работает",
    "Підтверджено": "Подтверждено",
    "Не підтверджено": "Не подтверждено",
    "Очікування": "Ожидание",
    "Перевіряється": "Проверяется",
    "Захищено": "Защищено",
    "Відключено": "Отключено",
    "Статус": "Статус",
    "VPN IP-адреса": "IP-адрес VPN",
    "Вхідний трафік": "Входящий трафик",
    "Вихідний трафік": "Исходящий трафик",
    "Час з’єднання": "Время соединения",
    "Завантаження": "Скорость загрузки",
    "Віддача": "Скорость отдачи",
    "Автовибір": "Автовыбор",
    "Увійдіть для вибору сервера": "Войдите, чтобы выбрать сервер",
    "Сервери відсутні": "Нет доступных серверов",
    "Увійдіть до KlyxVPN, щоб вибрати сервер":
        "Войдите в KlyxVPN для выбора сервера",
    "Увійти": "Войти",
    "Увійти в акаунт": "Войти в аккаунт",
    "Увійти в KlyxVPN": "Войти в KlyxVPN",
    "Створити профіль": "Создать профиль",
    "Створити профіль пристрою": "Создать профиль устройства",
    "Електронна пошта": "Электронная почта",
    "Пароль": "Пароль",
    "Скасувати": "Отмена",
    "Закрити": "Закрыть",
    "Потрібен вхід у KlyxVPN": "Требуется вход в KlyxVPN",
    "Увійдіть, щоб керувати своїми VPN-серверами":
        "Войдите для управления VPN-серверами",
    "Авторизуйтесь, щоб завантажити список локацій.":
        "Войдите для загрузки списка локаций.",
    "Оберіть сервер зі списку доступних для вашого акаунта":
        "Выберите сервер из доступных вашему аккаунту",
    "Доступних VPN-серверів поки немає": "Доступных VPN-серверов пока нет",
    "Оновіть перелік або перевірте доступ до серверів у білінгу.":
        "Обновите список или проверьте доступ к серверам в биллинге.",
    "Оновити": "Обновить",
    "Оновити сервери": "Обновить серверы",
    "Доступ до серверів і керування обліковим записом":
        "Доступ к серверам и управление аккаунтом",
    "Акаунт підключено": "Аккаунт подключён",
    "Оновити профіль": "Обновить профиль",
    "Вийти": "Выйти",
    "Перед виходом відключіть VPN.": "Перед выходом отключите VPN.",
    "Пошта": "Почта",
    "Логін": "Имя пользователя",
    "Профіль завантажується або сервер не надав дані.":
        "Профиль загружается или сервер не предоставил данные.",
    "Увійдіть у наявний акаунт або створіть профіль пристрою.":
        "Войдите или создайте профиль устройства.",
    "Стан VPN-компонентів та інструменти діагностики":
        "Компоненты VPN и диагностика",
    "Стан комп’ютера": "Состояние компьютера",
    "Адміністратор": "Администратор",
    "Доступний": "Доступен",
    "Недоступний": "Недоступен",
    "Не встановлено": "Не установлен",
    "Потрібні права адміністратора": "Нужны права администратора",
    "Доступ адміністратора: так": "Права администратора: есть",
    "Перевірити систему": "Проверить систему",
    "Повторити перевірку": "Проверить снова",
    "Системні дії": "Системные действия",
    "Для роботи VPN потрібні офіційний WireGuard і права адміністратора.":
        "Для работы VPN нужны официальный WireGuard и права администратора.",
    "Встановити WireGuard": "Установить WireGuard",
    "Заплановано": "Запланировано",
    "Kill Switch та автоматичне перепідключення ще не реалізовані.":
        "Kill Switch и автопереподключение пока не реализованы.",
    "Інформація про поточну збірку та VPN-компоненти":
        "Информация о сборке и VPN-компонентах",
    "Про KlyxVPN": "О KlyxVPN",
    "Окрема тестова Windows-версія VPN-клієнта з компактним Flat UI.":
        "Отдельный тестовый VPN-клиент Windows с компактным интерфейсом Flat.",
    "Відомості про застосунок": "Сведения о приложении",
    "Версія": "Версия",
    "Платформа": "Платформа",
    "VPN-ядро": "VPN-ядро",
    "VPN-тестування": "Тестирование VPN",
    "Підключення ще не підтверджено": "Подключение ещё не подтверждено",
    "Відкрити сайт": "Открыть сайт",
    "Сайт WireGuard": "Сайт WireGuard",
    "Автоматична перевірка оновлень ще не налаштована.":
        "Автоматическая проверка обновлений ещё не настроена.",
    "Встановити WireGuard для Windows?": "Установить WireGuard для Windows?",
    "Встановити": "Установить",
    "WireGuard встановлено. Перевір стан системи та права адміністратора.":
        "WireGuard установлен. Проверьте систему и права администратора.",
    "Автоматичне встановлення WireGuard не завершилось.":
        "Автоматическая установка WireGuard не завершилась.",
    "Офіційний сайт": "Официальный сайт",
    "Підтверджений статус VPN — лише після handshake.":
        "VPN считается защищённым только после handshake.",
    "Польща": "Польша",
    "Нідерланди": "Нидерланды",
    "США": "США",
    "Пристрій зник після прив’язки до VPN-сервера.":
        "Устройство исчезло после привязки к VPN-серверу.",
    "VPN API не зареєстрував цей комп’ютер.":
        "VPN API не зарегистрировал компьютер.",
    "Сервер не видав VPN IP для цього пристрою.":
        "Сервер не назначил VPN IP для устройства.",
    "Вибери VPN-сервер.": "Выберите VPN-сервер.",
    "Не вдалося відновити VPN-сеанс.": "Не удалось восстановить VPN-сеанс.",
    "Не вдалося виконати операцію. Перевір WireGuard та мережу.":
        "Не удалось выполнить операцию. Проверьте WireGuard и сеть.",
    "Не вдалося відкрити сайт KlyxVPN.": "Не удалось открыть сайт KlyxVPN.",
    "Не вдалося відкрити сторінку встановлення WireGuard.":
        "Не удалось открыть страницу установки WireGuard.",
    "Встановлення перервано або Windows Package Manager повернув помилку.":
        "Установка отменена или Windows Package Manager вернул ошибку.",
  },
  "pl": {
    "Оберіть доступний тариф для підключення VPN.":
        "Wybierz dostępny plan, aby połączyć się z VPN.",
    "Обрати тариф": "Wybierz plan",
    "Перейти до оплати": "Przejdź do płatności",
    "Створи акаунт KlyxVPN": "Utwórz konto KlyxVPN",
    "Дійсний до": "Ważny do",
    "Ключ пристрою вже зареєстрований в іншому акаунті.":
        "Klucz urządzenia jest już przypisany do innego konta.",
    "Досягнуто ліміту пристроїв тарифу.": "Osiągnięto limit urządzeń.",
    "Не вдалося перевірити акаунт.": "Nie udało się zweryfikować konta.",
    "Безкоштовний тариф недоступний при активній підписці.":
        "Darmowy plan jest niedostępny przy aktywnej subskrypcji.",
    "СТАН VPN НЕВІДОМИЙ": "NIEZNANY STAN VPN",
    "Kill Switch: захист під час роботи тунелю; після зупинки служби не гарантований.": "Kill Switch: ochrona podczas pracy tunelu; nie jest gwarantowana po zatrzymaniu usługi.",
    "Тема оформлення": "Motyw",
    "Світла": "Jasny",
    "Темна": "Ciemny",
    "Відмінна": "Doskonała",
    "Хороша": "Dobra",
    "Задовільна": "Średnia",
    "Слабка": "Słaba",
    "Невідома": "Nieznana",
    "Оцінка за затримкою до сервера":
        "Szacunek na podstawie opóźnienia serwera",
    "30 днів VPN безкоштовно": "30 dni VPN za darmo",
    "Створи акаунт за email за кілька кроків":
        "Utwórz konto przez e-mail w kilku krokach",
    "Реєстрація": "Rejestracja",
    "Один раз на акаунт": "Jeden raz na konto",
    "Активувати безкоштовно": "Aktywuj za darmo",
    "Активуй 30 днів VPN безкоштовно або обери платний тариф.":
        "Aktywuj VPN na 30 dni za darmo lub wybierz płatny plan.",
    "Безкоштовний тариф активується одразу. Для платних тарифів потрібне підтвердження оплати в білінгу.": "Darmowy plan aktywuje się od razu. Płatne plany wymagają potwierdzenia płatności.",
    "Тарифи": "Plany",
    "Оберіть тариф і перевіряйте термін дії своєї підписки":
        "Wybierz plan i sprawdź ważność subskrypcji",
    "Тариф активний": "Plan aktywny",
    "VPN потребує активного тарифу": "VPN wymaga aktywnego planu",
    "Реєстрація безкоштовна. VPN-доступ відкривається після підтвердженої оплати.": "Rejestracja jest bezpłatna. Dostęp do VPN wymaga potwierdzonej płatności.",
    "Оновити тарифи": "Odśwież plany",
    "Тарифи ще не налаштовані у білінгу.":
        "Brak skonfigurowanych planów w rozliczeniach.",
    "Онлайн-оплату ще не підключено. Рахунок не означає оплату. VPN відкриється тільки після підтвердження платежу в білінгу.": "Płatności online nie są jeszcze dostępne. Faktura nie jest potwierdzeniem zapłaty. Dostęp do VPN wymaga zatwierdzenia płatności.",
    "Поточний тариф": "Obecny plan",
    "Створити рахунок": "Utwórz fakturę",
    "Рахунок готовий. Завершіть оплату в браузері та оновіть підписку.":
        "Faktura gotowa. Zapłać w przeglądarce i odśwież subskrypcję.",
    "Не вдалося відкрити оплату.": "Nie udało się otworzyć płatności.",
    "Зареєструватися": "Zarejestruj się",
    "днів": "dni",
    "До": "Do",
    "пристроїв": "urządzeń",
    "Мбіт/с": "Mb/s",
    "Реєстрація KlyxVPN": "Rejestracja KlyxVPN",
    "Вкажи email і придумай пароль. Система автоматично присвоїть тобі особистий ID клієнта.":
        "Podaj e-mail i hasło. System automatycznie przydzieli ID klienta.",
    "Пароль (від 12 символів)": "Hasło (co najmniej 12 znaków)",
    "Повтори пароль": "Powtórz hasło",
    "Введи коректну електронну пошту": "Wpisz prawidłowy adres e-mail",
    "Пароль має містити 12–128 символів": "Hasło musi zawierać 12–128 znaków",
    "Паролі не збігаються": "Hasła się nie zgadzają",
    "Акаунт активується автоматично. VPN-доступ потребує оплаченого тарифу. Підтвердження email та відновлення пароля ще налаштовуються.": "Konto aktywuje się automatycznie. VPN wymaga opłaconego planu. Weryfikacja e-maila i odzyskiwanie hasła nie są jeszcze dostępne.",
    "Створити акаунт": "Utwórz konto",
    "Акаунт створено": "Konto utworzone",
    "Копіювати ID": "Kopiuj ID",
    "Перейти до тарифів": "Przejdź do planów",
    "Email або ID клієнта": "E-mail lub ID klienta",
    "ID клієнта": "ID klienta",
    "Зареєструватися за email": "Zarejestruj się przez e-mail",
    "Реєстрація за email": "Rejestracja e-mail",
    "Не вдалося завантажити тарифи із білінгу.": "Nie udało się pobrać planów.",
    "VPN потребує оплаченого тарифу": "VPN wymaga opłaconego planu",
    "Код профілю в білінгу:": "Kod profilu w panelu rozliczeń:",
    "Профіль очікує активації": "Profil oczekuje na aktywację",
    "Перевірити активацію": "Sprawdź aktywację",
    "Профіль збережено. Адміністратор має схвалити його в білінгу або перевірити обмеження доступу. Повторна перевірка не створює новий акаунт.": "Profil został zapisany. Administrator musi go zatwierdzić w panelu rozliczeniowym lub sprawdzić ograniczenie dostępu. Ponowne sprawdzenie nie utworzy nowego konta.",
    "Профіль очікує схвалення або вимкнений адміністратором.": "Profil oczekuje na zatwierdzenie lub został wyłączony przez administratora.",
    "Акаунт очікує схвалення або вимкнений адміністратором.": "Konto oczekuje na zatwierdzenie lub zostało wyłączone przez administratora.",
    "Доступ до акаунта обмежений адміністратором.":
        "Dostęp do konta jest ograniczony przez administratora.",
    "Акаунт заблоковано адміністратором.":
        "Konto zostało zablokowane przez administratora.",
    "Запустити від адміністратора": "Uruchom jako administrator",
    "Запустити від адміністратора?": "Uruchomić KlyxVPN jako administrator?",
    "Перезапустити": "Uruchom ponownie",
    "Для створення VPN-тунелю WireGuard Windows потрібне підтвердження адміністратора (UAC). Після підтвердження KlyxVPN перезапуститься. Якщо використовується інший обліковий запис Windows, може знадобитися повторний вхід у KlyxVPN.": "Aby utworzyć tunel WireGuard, system Windows wymaga potwierdzenia uprawnień administratora (UAC). KlyxVPN uruchomi się ponownie. Przy innym koncie Windows może być potrzebne ponowne logowanie.",
    "Не вдалося запустити KlyxVPN від адміністратора. Перевір запит Windows UAC або запусти ярлик від адміністратора.": "Nie udało się uruchomić KlyxVPN jako administrator. Sprawdź monit UAC lub uruchom skrót jako administrator.",
    "Для підключення адміністратор має розблокувати акаунт у панелі KlyxVPN.": "Administrator musi odblokować konto w panelu KlyxVPN przed połączeniem.",
    "Не вдалося встановити WireGuard автоматично. Скористайся офіційним інсталятором на wireguard.com/install та натисни повторну перевірку.": "Automatyczna instalacja WireGuard nie powiodła się. Zainstaluj go z wireguard.com/install i sprawdź ponownie.",
    "KlyxVPN використовує офіційний WireGuard для створення VPN-тунелю. Windows запросить дозвіл адміністратора (UAC). Буде встановлено пакет WireGuard.WireGuard через Windows Package Manager. Це не підключить VPN автоматично.": "KlyxVPN korzysta z oficjalnego WireGuard. Windows poprosi o uprawnienia administratora (UAC). Pakiet zostanie zainstalowany przez Windows Package Manager. VPN nie połączy się automatycznie.",
    "Доступно": "Dostępnych",
    "Вийти з програми": "Zamknij aplikację",
    "Відкрити KlyxVPN": "Otwórz KlyxVPN",
    "Не вдалося перевірити затримку серверів.":
        "Nie udało się sprawdzić opóźnienia serwerów.",
    "Не вдалося виміряти затримку серверів. Обери сервер вручну.":
        "Nie udało się zmierzyć opóźnienia. Wybierz serwer ręcznie.",
    "Kill Switch ще не реалізований.": "Kill Switch nie jest jeszcze dostępny.",
    "Відновлювати VPN лише після вашого підключення, поки KlyxVPN працює.":
        "Łącz ponownie tylko po Twoim połączeniu, gdy KlyxVPN działa.",
    "Автоматичне перепідключення": "Automatyczne ponowne łączenie",
    "Як у системі": "Jak w systemie",
    "Автоматично визначається за мовою Windows":
        "Domyślnie język systemu Windows",
    "Мова інтерфейсу": "Język interfejsu",
    "Підключення": "Połączenie",
    "VPN-локації": "Lokalizacje VPN",
    "Мій акаунт": "Moje konto",
    "Налаштування": "Ustawienia",
    "Про версію": "O aplikacji",
    "Захищене підключення": "Bezpieczne połączenie",
    "Твій VPN — безпека, приватність та свобода в інтернеті":
        "Twój VPN — bezpieczeństwo, prywatność i wolność online",
    "VPN ВІДКЛЮЧЕНО": "VPN ROZŁĄCZONY",
    "VPN ПІДКЛЮЧЕНО": "VPN POŁĄCZONY",
    "ОЧІКУЄМО HANDSHAKE": "OCZEKIWANIE NA HANDSHAKE",
    "Підключити": "Połącz",
    "Відключити": "Rozłącz",
    "Зачекайте...": "Czekaj...",
    "Стан системи": "Stan systemu",
    "Поточне з’єднання": "Bieżące połączenie",
    "VPN-служба": "Usługa VPN",
    "WireGuard для Windows": "WireGuard dla Windows",
    "WireGuard встановлено": "WireGuard zainstalowany",
    "Встановлено": "Zainstalowany",
    "Відсутній": "Brak",
    "Вимкнена": "Wyłączona",
    "Запущена": "Uruchomiona",
    "Працює": "Działa",
    "Підтверджено": "Potwierdzono",
    "Не підтверджено": "Niepotwierdzono",
    "Очікування": "Oczekiwanie",
    "Перевіряється": "Sprawdzanie",
    "Захищено": "Zabezpieczono",
    "Відключено": "Rozłączono",
    "Статус": "Status",
    "VPN IP-адреса": "Adres IP VPN",
    "Вхідний трафік": "Pobrane dane",
    "Вихідний трафік": "Wysłane dane",
    "Час з’єднання": "Czas połączenia",
    "Завантаження": "Prędkość pobierania",
    "Віддача": "Prędkość wysyłania",
    "Автовибір": "Wybór automatyczny",
    "Увійдіть для вибору сервера": "Zaloguj się, aby wybrać serwer",
    "Сервери відсутні": "Brak serwerów",
    "Увійдіть до KlyxVPN, щоб вибрати сервер":
        "Zaloguj się do KlyxVPN, aby wybrać serwer",
    "Увійти": "Zaloguj się",
    "Увійти в акаунт": "Zaloguj się",
    "Увійти в KlyxVPN": "Zaloguj się do KlyxVPN",
    "Створити профіль": "Utwórz profil",
    "Створити профіль пристрою": "Utwórz profil urządzenia",
    "Електронна пошта": "Adres e-mail",
    "Пароль": "Hasło",
    "Скасувати": "Anuluj",
    "Закрити": "Zamknij",
    "Потрібен вхід у KlyxVPN": "Wymagane logowanie do KlyxVPN",
    "Увійдіть, щоб керувати своїми VPN-серверами":
        "Zaloguj się, by zarządzać serwerami VPN",
    "Авторизуйтесь, щоб завантажити список локацій.":
        "Zaloguj się, aby wczytać listę lokalizacji.",
    "Оберіть сервер зі списку доступних для вашого акаунта":
        "Wybierz serwer dostępny dla Twojego konta",
    "Доступних VPN-серверів поки немає": "Brak dostępnych serwerów VPN",
    "Оновіть перелік або перевірте доступ до серверів у білінгу.":
        "Odśwież listę lub sprawdź dostęp w panelu rozliczeń.",
    "Оновити": "Odśwież",
    "Оновити сервери": "Odśwież serwery",
    "Доступ до серверів і керування обліковим записом":
        "Dostęp do serwerów i zarządzanie kontem",
    "Акаунт підключено": "Konto połączone",
    "Оновити профіль": "Odśwież profil",
    "Вийти": "Wyloguj się",
    "Перед виходом відключіть VPN.": "Rozłącz VPN przed wylogowaniem.",
    "Пошта": "E-mail",
    "Логін": "Nazwa użytkownika",
    "Профіль завантажується або сервер не надав дані.":
        "Profil jest ładowany lub serwer nie podał danych.",
    "Увійдіть у наявний акаунт або створіть профіль пристрою.":
        "Zaloguj się lub utwórz profil urządzenia.",
    "Стан VPN-компонентів та інструменти діагностики":
        "Składniki VPN i diagnostyka",
    "Стан комп’ютера": "Stan komputera",
    "Адміністратор": "Administrator",
    "Доступний": "Dostępny",
    "Недоступний": "Niedostępny",
    "Не встановлено": "Nie zainstalowano",
    "Потрібні права адміністратора": "Wymagane uprawnienia administratora",
    "Доступ адміністратора: так": "Uprawnienia administratora: tak",
    "Перевірити систему": "Sprawdź system",
    "Повторити перевірку": "Sprawdź ponownie",
    "Системні дії": "Działania systemowe",
    "Для роботи VPN потрібні офіційний WireGuard і права адміністратора.":
        "Do działania VPN potrzebne są WireGuard i uprawnienia administratora.",
    "Встановити WireGuard": "Zainstaluj WireGuard",
    "Заплановано": "Planowane",
    "Kill Switch та автоматичне перепідключення ще не реалізовані.":
        "Kill Switch i automatyczne ponowne łączenie nie są jeszcze dostępne.",
    "Інформація про поточну збірку та VPN-компоненти":
        "Informacje o wersji i składnikach VPN",
    "Про KlyxVPN": "O KlyxVPN",
    "Окрема тестова Windows-версія VPN-клієнта з компактним Flat UI.":
        "Oddzielna testowa wersja klienta VPN Windows z interfejsem Flat.",
    "Відомості про застосунок": "Informacje o aplikacji",
    "Версія": "Wersja",
    "Платформа": "Platforma",
    "VPN-ядро": "Silnik VPN",
    "VPN-тестування": "Testy VPN",
    "Підключення ще не підтверджено":
        "Połączenie nie zostało jeszcze zweryfikowane",
    "Відкрити сайт": "Otwórz stronę",
    "Сайт WireGuard": "Strona WireGuard",
    "Автоматична перевірка оновлень ще не налаштована.":
        "Automatyczne sprawdzanie aktualizacji nie jest skonfigurowane.",
    "Встановити WireGuard для Windows?": "Zainstalować WireGuard dla Windows?",
    "Встановити": "Zainstaluj",
    "WireGuard встановлено. Перевір стан системи та права адміністратора.": "WireGuard został zainstalowany. Sprawdź stan systemu i uprawnienia administratora.",
    "Автоматичне встановлення WireGuard не завершилось.":
        "Automatyczna instalacja WireGuard nie została ukończona.",
    "Офіційний сайт": "Oficjalna strona",
    "Підтверджений статус VPN — лише після handshake.":
        "Status VPN jest potwierdzany dopiero po handshake.",
    "Польща": "Polska",
    "Нідерланди": "Holandia",
    "США": "USA",
    "Пристрій зник після прив’язки до VPN-сервера.":
        "Nie znaleziono urządzenia po przypisaniu do VPN.",
    "VPN API не зареєстрував цей комп’ютер.":
        "API VPN nie zarejestrowało komputera.",
    "Сервер не видав VPN IP для цього пристрою.":
        "Serwer nie przydzielił adresu VPN IP urządzeniu.",
    "Вибери VPN-сервер.": "Wybierz serwer VPN.",
    "Не вдалося відновити VPN-сеанс.": "Nie udało się przywrócić sesji VPN.",
    "Не вдалося виконати операцію. Перевір WireGuard та мережу.":
        "Operacja nie powiodła się. Sprawdź WireGuard i sieć.",
    "Не вдалося відкрити сайт KlyxVPN.":
        "Nie udało się otworzyć strony KlyxVPN.",
    "Не вдалося відкрити сторінку встановлення WireGuard.":
        "Nie udało się otworzyć strony instalacji WireGuard.",
    "Встановлення перервано або Windows Package Manager повернув помилку.": "Instalacja została anulowana lub Windows Package Manager zgłosił błąd.",
  },
  "nl": {
    "Оберіть доступний тариф для підключення VPN.":
        "Kies een beschikbaar abonnement om VPN te gebruiken.",
    "Обрати тариф": "Kies abonnement",
    "Перейти до оплати": "Ga naar betaling",
    "Створи акаунт KlyxVPN": "Maak een KlyxVPN-account aan",
    "Дійсний до": "Geldig tot",
    "Ключ пристрою вже зареєстрований в іншому акаунті.":
        "De apparaatsleutel is al geregistreerd bij een ander account.",
    "Досягнуто ліміту пристроїв тарифу.": "Apparaatlimiet bereikt.",
    "Не вдалося перевірити акаунт.": "Account kon niet worden gecontroleerd.",
    "Безкоштовний тариф недоступний при активній підписці.":
        "Gratis abonnement niet beschikbaar bij een actief abonnement.",
    "СТАН VPN НЕВІДОМИЙ": "VPN-STATUS ONBEKEND",
    "Kill Switch: захист під час роботи тунелю; після зупинки служби не гарантований.": "Kill Switch: bescherming tijdens de tunnel; niet gegarandeerd na het stoppen van de service.",
    "Тема оформлення": "Weergave",
    "Світла": "Licht",
    "Темна": "Donker",
    "Відмінна": "Uitstekend",
    "Хороша": "Goed",
    "Задовільна": "Redelijk",
    "Слабка": "Zwak",
    "Невідома": "Onbekend",
    "Оцінка за затримкою до сервера": "Geschat op basis van serververtraging",
    "30 днів VPN безкоштовно": "30 dagen gratis VPN",
    "Створи акаунт за email за кілька кроків":
        "Maak in enkele stappen een account aan met e-mail",
    "Реєстрація": "Registreren",
    "Один раз на акаунт": "Eenmalig per account",
    "Активувати безкоштовно": "Gratis activeren",
    "Активуй 30 днів VPN безкоштовно або обери платний тариф.":
        "Activeer 30 dagen gratis VPN of kies een betaald abonnement.",
    "Безкоштовний тариф активується одразу. Для платних тарифів потрібне підтвердження оплати в білінгу.": "Het gratis abonnement wordt direct geactiveerd. Betaalde abonnementen vereisen betalingsbevestiging.",
    "Тарифи": "Abonnementen",
    "Оберіть тариф і перевіряйте термін дії своєї підписки":
        "Kies een abonnement en bekijk de vervaldatum",
    "Тариф активний": "Abonnement actief",
    "VPN потребує активного тарифу": "VPN vereist een actief abonnement",
    "Реєстрація безкоштовна. VPN-доступ відкривається після підтвердженої оплати.":
        "Registratie is gratis. VPN-toegang start na bevestigde betaling.",
    "Оновити тарифи": "Abonnementen vernieuwen",
    "Тарифи ще не налаштовані у білінгу.":
        "Er zijn nog geen abonnementen ingesteld.",
    "Онлайн-оплату ще не підключено. Рахунок не означає оплату. VPN відкриється тільки після підтвердження платежу в білінгу.": "Online betalen is nog niet beschikbaar. Een factuur is geen betaling. VPN wordt pas actief na betalingsbevestiging.",
    "Поточний тариф": "Huidig abonnement",
    "Створити рахунок": "Factuur aanmaken",
    "Рахунок готовий. Завершіть оплату в браузері та оновіть підписку.":
        "Factuur gereed. Betaal in je browser en vernieuw het abonnement.",
    "Не вдалося відкрити оплату.": "Betaling openen is mislukt.",
    "Зареєструватися": "Registreren",
    "днів": "dagen",
    "До": "Tot",
    "пристроїв": "apparaten",
    "Мбіт/с": "Mbit/s",
    "Реєстрація KlyxVPN": "KlyxVPN-registratie",
    "Вкажи email і придумай пароль. Система автоматично присвоїть тобі особистий ID клієнта.": "Vul je e-mailadres en een wachtwoord in. Je klant-ID wordt automatisch aangemaakt.",
    "Пароль (від 12 символів)": "Wachtwoord (minimaal 12 tekens)",
    "Повтори пароль": "Herhaal wachtwoord",
    "Введи коректну електронну пошту": "Voer een geldig e-mailadres in",
    "Пароль має містити 12–128 символів":
        "Wachtwoord moet 12–128 tekens bevatten",
    "Паролі не збігаються": "Wachtwoorden komen niet overeen",
    "Акаунт активується автоматично. VPN-доступ потребує оплаченого тарифу. Підтвердження email та відновлення пароля ще налаштовуються.": "Je account wordt automatisch geactiveerd. VPN vereist een betaald abonnement. E-mailverificatie en wachtwoordherstel zijn nog niet beschikbaar.",
    "Створити акаунт": "Account aanmaken",
    "Акаунт створено": "Account aangemaakt",
    "Копіювати ID": "ID kopiëren",
    "Перейти до тарифів": "Bekijk abonnementen",
    "Email або ID клієнта": "E-mail of klant-ID",
    "ID клієнта": "Klant-ID",
    "Зареєструватися за email": "Registreren met e-mail",
    "Реєстрація за email": "E-mailregistratie",
    "Не вдалося завантажити тарифи із білінгу.": "Kon abonnementen niet laden.",
    "VPN потребує оплаченого тарифу": "VPN vereist een betaald abonnement",
    "Код профілю в білінгу:": "Profielcode in het facturatiepaneel:",
    "Профіль очікує активації": "Profiel wacht op activering",
    "Перевірити активацію": "Activering controleren",
    "Профіль збережено. Адміністратор має схвалити його в білінгу або перевірити обмеження доступу. Повторна перевірка не створює новий акаунт.": "Je profiel is opgeslagen. Een beheerder moet het goedkeuren in het facturatiepaneel of de toegangsbeperking controleren. Opnieuw controleren maakt geen nieuw account aan.",
    "Профіль очікує схвалення або вимкнений адміністратором.":
        "Profiel wacht op goedkeuring of is uitgeschakeld door een beheerder.",
    "Акаунт очікує схвалення або вимкнений адміністратором.":
        "Account wacht op goedkeuring of is uitgeschakeld door een beheerder.",
    "Доступ до акаунта обмежений адміністратором.":
        "Accounttoegang is beperkt door een beheerder.",
    "Акаунт заблоковано адміністратором.":
        "Account geblokkeerd door een beheerder.",
    "Запустити від адміністратора": "Als administrator uitvoeren",
    "Запустити від адміністратора?": "KlyxVPN als administrator uitvoeren?",
    "Перезапустити": "Opnieuw starten",
    "Для створення VPN-тунелю WireGuard Windows потрібне підтвердження адміністратора (UAC). Після підтвердження KlyxVPN перезапуститься. Якщо використовується інший обліковий запис Windows, може знадобитися повторний вхід у KlyxVPN.": "Windows heeft beheerdersrechten (UAC) nodig om een WireGuard-tunnel te maken. KlyxVPN start daarna opnieuw op. Met een ander Windows-account moet je mogelijk opnieuw inloggen.",
    "Не вдалося запустити KlyxVPN від адміністратора. Перевір запит Windows UAC або запусти ярлик від адміністратора.": "KlyxVPN kon niet als administrator worden gestart. Controleer de UAC-melding of start de snelkoppeling als administrator.",
    "Для підключення адміністратор має розблокувати акаунт у панелі KlyxVPN.": "Een beheerder moet dit account in het KlyxVPN-paneel ontgrendelen voordat je verbinding kunt maken.",
    "Не вдалося встановити WireGuard автоматично. Скористайся офіційним інсталятором на wireguard.com/install та натисни повторну перевірку.": "Automatische WireGuard-installatie mislukt. Installeer via wireguard.com/install en controleer opnieuw.",
    "KlyxVPN використовує офіційний WireGuard для створення VPN-тунелю. Windows запросить дозвіл адміністратора (UAC). Буде встановлено пакет WireGuard.WireGuard через Windows Package Manager. Це не підключить VPN автоматично.": "KlyxVPN gebruikt officiële WireGuard. Windows vraagt beheerdersrechten (UAC). Windows Package Manager installeert WireGuard.WireGuard. VPN wordt niet automatisch verbonden.",
    "Доступно": "Beschikbaar",
    "Вийти з програми": "App afsluiten",
    "Відкрити KlyxVPN": "KlyxVPN openen",
    "Не вдалося перевірити затримку серверів.":
        "Serverlatentie controleren mislukt.",
    "Не вдалося виміряти затримку серверів. Обери сервер вручну.":
        "Serverlatentie meten mislukt. Kies handmatig een server.",
    "Kill Switch ще не реалізований.": "Kill Switch is nog niet beschikbaar.",
    "Відновлювати VPN лише після вашого підключення, поки KlyxVPN працює.":
        "Alleen opnieuw verbinden na jouw verbinding, zolang KlyxVPN draait.",
    "Автоматичне перепідключення": "Automatisch opnieuw verbinden",
    "Як у системі": "Systeemstandaard",
    "Автоматично визначається за мовою Windows": "Standaard de Windows-taal",
    "Мова інтерфейсу": "Interfacetaal",
    "Підключення": "Verbinding",
    "VPN-локації": "VPN-locaties",
    "Мій акаунт": "Mijn account",
    "Налаштування": "Instellingen",
    "Про версію": "Over de app",
    "Захищене підключення": "Beveiligde verbinding",
    "Твій VPN — безпека, приватність та свобода в інтернеті":
        "Jouw VPN — veiligheid, privacy en vrijheid online",
    "VPN ВІДКЛЮЧЕНО": "VPN VERBROKEN",
    "VPN ПІДКЛЮЧЕНО": "VPN VERBONDEN",
    "ОЧІКУЄМО HANDSHAKE": "WACHT OP HANDSHAKE",
    "Підключити": "Verbinden",
    "Відключити": "Verbreken",
    "Зачекайте...": "Even geduld...",
    "Стан системи": "Systeemstatus",
    "Поточне з’єднання": "Huidige verbinding",
    "VPN-служба": "VPN-service",
    "WireGuard для Windows": "WireGuard voor Windows",
    "WireGuard встановлено": "WireGuard geïnstalleerd",
    "Встановлено": "Geïnstalleerd",
    "Відсутній": "Ontbreekt",
    "Вимкнена": "Gestopt",
    "Запущена": "Actief",
    "Працює": "Actief",
    "Підтверджено": "Bevestigd",
    "Не підтверджено": "Niet bevestigd",
    "Очікування": "Wachten",
    "Перевіряється": "Controleren",
    "Захищено": "Beveiligd",
    "Відключено": "Verbroken",
    "Статус": "Status",
    "VPN IP-адреса": "VPN-IP-adres",
    "Вхідний трафік": "Ontvangen verkeer",
    "Вихідний трафік": "Verzonden verkeer",
    "Час з’єднання": "Verbindingstijd",
    "Завантаження": "Downloadsnelheid",
    "Віддача": "Uploadsnelheid",
    "Автовибір": "Automatisch kiezen",
    "Увійдіть для вибору сервера": "Log in om een server te kiezen",
    "Сервери відсутні": "Geen servers beschikbaar",
    "Увійдіть до KlyxVPN, щоб вибрати сервер":
        "Log in bij KlyxVPN om een server te kiezen",
    "Увійти": "Inloggen",
    "Увійти в акаунт": "Inloggen",
    "Увійти в KlyxVPN": "Inloggen bij KlyxVPN",
    "Створити профіль": "Profiel maken",
    "Створити профіль пристрою": "Apparaatprofiel maken",
    "Електронна пошта": "E-mail",
    "Пароль": "Wachtwoord",
    "Скасувати": "Annuleren",
    "Закрити": "Sluiten",
    "Потрібен вхід у KlyxVPN": "Inloggen bij KlyxVPN vereist",
    "Увійдіть, щоб керувати своїми VPN-серверами":
        "Log in om je VPN-servers te beheren",
    "Авторизуйтесь, щоб завантажити список локацій.":
        "Log in om locaties te laden.",
    "Оберіть сервер зі списку доступних для вашого акаунта":
        "Kies een server die beschikbaar is voor je account",
    "Доступних VPN-серверів поки немає": "Nog geen VPN-servers beschikbaar",
    "Оновіть перелік або перевірте доступ до серверів у білінгу.":
        "Vernieuw de lijst of controleer je toegang in het account.",
    "Оновити": "Vernieuwen",
    "Оновити сервери": "Servers vernieuwen",
    "Доступ до серверів і керування обліковим записом":
        "Servertoegang en accountbeheer",
    "Акаунт підключено": "Account verbonden",
    "Оновити профіль": "Profiel vernieuwen",
    "Вийти": "Uitloggen",
    "Перед виходом відключіть VPN.": "Verbreek VPN voordat je uitlogt.",
    "Пошта": "E-mail",
    "Логін": "Gebruikersnaam",
    "Профіль завантажується або сервер не надав дані.":
        "Profiel wordt geladen of server gaf geen gegevens.",
    "Увійдіть у наявний акаунт або створіть профіль пристрою.":
        "Log in of maak een apparaatprofiel.",
    "Стан VPN-компонентів та інструменти діагностики":
        "VPN-onderdelen en diagnose",
    "Стан комп’ютера": "Computerstatus",
    "Адміністратор": "Beheerder",
    "Доступний": "Beschikbaar",
    "Недоступний": "Niet beschikbaar",
    "Не встановлено": "Niet geïnstalleerd",
    "Потрібні права адміністратора": "Beheerdersrechten vereist",
    "Доступ адміністратора: так": "Beheerderstoegang: ja",
    "Перевірити систему": "Systeem controleren",
    "Повторити перевірку": "Opnieuw controleren",
    "Системні дії": "Systeemacties",
    "Для роботи VPN потрібні офіційний WireGuard і права адміністратора.":
        "Voor de VPN zijn WireGuard en beheerdersrechten vereist.",
    "Встановити WireGuard": "WireGuard installeren",
    "Заплановано": "Gepland",
    "Kill Switch та автоматичне перепідключення ще не реалізовані.": "Kill Switch en automatisch opnieuw verbinden zijn nog niet beschikbaar.",
    "Інформація про поточну збірку та VPN-компоненти":
        "Informatie over deze versie en VPN-onderdelen",
    "Про KlyxVPN": "Over KlyxVPN",
    "Окрема тестова Windows-версія VPN-клієнта з компактним Flat UI.": "Aparte testversie van de Windows-VPN-client met compacte Flat-interface.",
    "Відомості про застосунок": "Applicatiegegevens",
    "Версія": "Versie",
    "Платформа": "Platform",
    "VPN-ядро": "VPN-engine",
    "VPN-тестування": "VPN-tests",
    "Підключення ще не підтверджено": "Verbinding nog niet bevestigd",
    "Відкрити сайт": "Website openen",
    "Сайт WireGuard": "WireGuard-website",
    "Автоматична перевірка оновлень ще не налаштована.":
        "Automatische updatecontrole is nog niet ingesteld.",
    "Встановити WireGuard для Windows?": "WireGuard voor Windows installeren?",
    "Встановити": "Installeren",
    "WireGuard встановлено. Перевір стан системи та права адміністратора.": "WireGuard geïnstalleerd. Controleer de systeemstatus en beheerdersrechten.",
    "Автоматичне встановлення WireGuard не завершилось.":
        "Automatische installatie van WireGuard is niet voltooid.",
    "Офіційний сайт": "Officiële website",
    "Підтверджений статус VPN — лише після handshake.":
        "VPN-status is pas bevestigd na een handshake.",
    "Польща": "Polen",
    "Нідерланди": "Nederland",
    "США": "Verenigde Staten",
    "Пристрій зник після прив’язки до VPN-сервера.":
        "Apparaat niet gevonden na VPN-registratie.",
    "VPN API не зареєстрував цей комп’ютер.":
        "VPN-API heeft deze computer niet geregistreerd.",
    "Сервер не видав VPN IP для цього пристрою.":
        "Server heeft geen VPN-IP toegewezen.",
    "Вибери VPN-сервер.": "Kies een VPN-server.",
    "Не вдалося відновити VPN-сеанс.": "VPN-sessie herstellen mislukt.",
    "Не вдалося виконати операцію. Перевір WireGuard та мережу.":
        "Bewerking mislukt. Controleer WireGuard en netwerk.",
    "Не вдалося відкрити сайт KlyxVPN.": "KlyxVPN-website openen mislukt.",
    "Не вдалося відкрити сторінку встановлення WireGuard.":
        "WireGuard-installatiepagina openen mislukt.",
    "Встановлення перервано або Windows Package Manager повернув помилку.":
        "Installatie geannuleerd of Windows Package Manager gaf een fout.",
  },
};

/// Drop-in equivalent for Text: resolves language when the widget is built.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textDirection,
    this.textScaler,
    this.locale,
    this.strutStyle,
    this.semanticsLabel,
  });
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool? softWrap;
  final TextDirection? textDirection;
  final TextScaler? textScaler;
  final Locale? locale;
  final StrutStyle? strutStyle;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text(
    LanguageSettings.translate(Localizations.localeOf(context), data),
    style: style,
    textAlign: textAlign,
    overflow: overflow,
    maxLines: maxLines,
    softWrap: softWrap,
    textDirection: textDirection,
    textScaler: textScaler,
    locale: locale,
    strutStyle: strutStyle,
    semanticsLabel: semanticsLabel,
  );
}
