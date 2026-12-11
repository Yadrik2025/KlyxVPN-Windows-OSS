import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class KlyxApiError implements Exception {
  const KlyxApiError(this.message, [this.status]);
  final String message;
  final int? status;
  @override
  String toString() => message;
}

class KlyxApi {
  KlyxApi({http.Client? client, FlutterSecureStorage? storage})
    : _client = client ?? http.Client(),
      _storage = storage ?? const FlutterSecureStorage();

  /// Show actionable validation feedback, never echo user input from API errors.
  static String errorMessage(int status, String body) {
    final fallback = switch (status) {
      402 => 'Для VPN потрібна активна підписка (безкоштовна або оплачена). Відкрий «Тарифи».',
      409 => 'Акаунт або рахунок уже існує.',
      429 => 'Забагато спроб. Зачекай і спробуй знову.',
      503 => 'Реєстрація або білінг тимчасово недоступні.',
      _ => 'API повернув помилку $status.',
    };
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) return fallback;
      final detail = decoded['detail'];
      if (status == 409 && detail is String) {
        if (detail == 'Public key already registered') {
          return 'Ключ пристрою вже зареєстрований в іншому акаунті.';
        }
        if (detail == 'Device limit reached') {
          return 'Досягнуто ліміту пристроїв тарифу.';
        }
      }
      if (status == 422 && detail is List) {
        const fieldNames = <String, String>{
          'identifier': 'ідентифікатор інсталяції',
          'password': 'пароль',
          'email': 'електронна пошта',
          'public_key': 'ключ пристрою',
          'label': 'назва пристрою',
          'body': 'дані запиту',
        };
        final issues = <String>[];
        for (final issue in detail.whereType<Map>().take(3)) {
          final location = issue['loc'];
          final field = location is List && location.isNotEmpty
              ? location.last.toString()
              : 'body';
          final label = fieldNames[field] ?? 'дані запиту';
          final type = issue['type']?.toString() ?? '';
          final context = issue['ctx'];
          final limit = context is Map
              ? context['min_length'] ?? context['max_length']
              : null;
          final explanation = switch (type) {
            'missing' => 'не заповнено',
            'string_too_short' =>
              limit == null ? 'замала довжина' : 'мінімум $limit символів',
            'string_too_long' =>
              limit == null ? 'завелика довжина' : 'максимум $limit символів',
            'json_invalid' => 'невірний формат JSON',
            _ => 'неправильний формат або значення',
          };
          issues.add('$label: $explanation');
        }
        if (issues.isNotEmpty) {
          return 'Сервер відхилив дані (422): ${issues.join('; ')}.';
        }
      }
    } catch (_) {
      // Preserve a safe fallback when the API returns unexpected data.
    }
    return fallback;
  }

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://klyx.life',
  );

  final http.Client _client;
  final FlutterSecureStorage _storage;

  static const tokenKey = 'klyx_windows_token_v1';
  static const refreshKey = 'klyx_windows_refresh_v1';
  Future<String?>? _refreshInProgress;
  static const accountKey = 'klyx_windows_account_v1';
  static const customerIdKey = 'klyx_windows_client_id_v1';
  static const capability = '1';
  static const erasedKey = 'klyx_windows_erased_v1';

  Future<bool> get accountErased async =>
      await _storage.read(key: erasedKey) == '1';

  static const desktopCheckoutPath = '/api/account/desktop-checkout';

  Uri endpoint(String path) {
    if (path == desktopCheckoutPath) {
      return Uri.https('account.klyx.life', path);
    }
    final base = Uri.parse(baseUrl);
    if (base.scheme != 'https' ||
        base.userInfo.isNotEmpty ||
        base.query.isNotEmpty ||
        base.fragment.isNotEmpty) {
      throw const KlyxApiError('VPN API має використовувати HTTPS.');
    }
    return base.replace(path: path);
  }

  Future<dynamic> request(
    String method,
    String path, {
    Object? data,
    bool authenticated = true,
    bool managedNodeCapability = false,
    Map<String, String>? extraHeaders,
    bool didRetryRefresh = false,
  }) async {
    var token = authenticated ? await _storage.read(key: tokenKey) : null;
    if (authenticated && (token == null || token.isEmpty)) {
      token = await _renewAccessToken();
    }
    if (authenticated && (token == null || token.isEmpty)) {
      throw const KlyxApiError('Спочатку увійдіть в акаунт.', 401);
    }
    final headers = <String, String>{
      'Accept': 'application/json',
      'User-Agent': 'KlyxVPN-Windows/0.5.1',
      'X-Klyx-Platform': 'windows',
    };
    if (data != null) headers['Content-Type'] = 'application/json';
    if (authenticated) headers['Authorization'] = 'Bearer $token';
    if (managedNodeCapability) headers['X-Klyx-Node-Enrollment'] = capability;
    if (extraHeaders != null) headers.addAll(extraHeaders);

    final r = http.Request(method, endpoint(path))
      ..followRedirects = false
      ..headers.addAll(headers);
    if (data != null) {
      final authPath =
          path == '/v1/auth/login' ||
          path == '/v1/auth/register' ||
          path == '/v1/auth/installation';
      r.body = jsonEncode(
        authPath && data is Map<String, dynamic>
            ? {...data, 'platform': 'windows'}
            : data,
      );
    }
    try {
      final streamed = await _client
          .send(r)
          .timeout(const Duration(seconds: 15));
      if (streamed.contentLength != null &&
          streamed.contentLength! > 1024 * 1024) {
        throw const KlyxApiError('Завелика відповідь сервера.');
      }
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 15));
      if (response.bodyBytes.length > 1024 * 1024) {
        throw const KlyxApiError('Завелика відповідь сервера.');
      }
      if (response.statusCode == 423) {
        // Installation accounts may be created successfully but disabled
        // until billing approval. Keep their stored installation identity:
        // generating another one would evade the administrator's decision.
        if (authenticated) await _storage.delete(key: tokenKey);
        final message = switch (path) {
          '/v1/auth/installation' =>
            'Профіль очікує схвалення або вимкнений адміністратором.',
          '/v1/auth/login' =>
            'Акаунт очікує схвалення або вимкнений адміністратором.',
          _ => 'Доступ до акаунта обмежений адміністратором.',
        };
        throw KlyxApiError(message, 423);
      }
      if (response.statusCode == 410) {
        await clearErasedAccount();
        throw const KlyxApiError('Акаунт видалено. Дані очищені.', 410);
      }
      if (response.statusCode == 401) {
        if (authenticated && !didRetryRefresh) {
          final renewed = await _renewAccessToken();
          if (renewed != null && renewed.isNotEmpty) {
            return await request(
              method,
              path,
              data: data,
              authenticated: authenticated,
              managedNodeCapability: managedNodeCapability,
              extraHeaders: extraHeaders,
              didRetryRefresh: true,
            );
          }
        }
        if (authenticated) {
          if (didRetryRefresh) await _storage.delete(key: refreshKey);
          await _storage.delete(key: tokenKey);
          throw const KlyxApiError('Сеанс закінчився. Увійдіть повторно.', 401);
        }
        throw const KlyxApiError('Невірна електронна пошта або пароль.', 401);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw KlyxApiError(
          errorMessage(response.statusCode, response.body),
          response.statusCode,
        );
      }
      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on KlyxApiError {
      rethrow;
    } catch (_) {
      throw const KlyxApiError('Немає з’єднання з KlyxVPN API.');
    }
  }

  Future<bool> get hasSession async {
    final token = await _storage.read(key: tokenKey);
    final refresh = await _storage.read(key: refreshKey);
    return (token != null && token.isNotEmpty) ||
        (refresh != null && refresh.isNotEmpty);
  }

  /// Rotate a refresh token in Windows secure storage; never save passwords.
  Future<String?> _renewAccessToken() {
    final pending = _refreshInProgress;
    if (pending != null) return pending;
    final ongoing = _performRefresh();
    _refreshInProgress = ongoing;
    return ongoing.whenComplete(() => _refreshInProgress = null);
  }

  Future<String?> _performRefresh() async {
    final oldRefresh = await _storage.read(key: refreshKey);
    if (oldRefresh == null || oldRefresh.isEmpty) return null;
    try {
      final result = await request(
        'POST',
        '/v1/auth/refresh',
        authenticated: false,
        data: {'refresh_token': oldRefresh},
      ) as Map;
      final access = result['access_token']?.toString() ?? '';
      final rotated = result['refresh_token']?.toString() ?? '';
      if (access.isEmpty || rotated.isEmpty) return null;
      await _storage.write(key: refreshKey, value: rotated);
      await _storage.write(key: tokenKey, value: access);
      return access;
    } on KlyxApiError catch (error) {
      if (error.status == 401 || error.status == 410 || error.status == 423) {
        await _storage.delete(key: refreshKey);
        await _storage.delete(key: tokenKey);
      }
      // A network outage is not a logout. Keep the token to retry later.
      return null;
    }
  }

  /// Only reports whether an installation profile exists. Never exposes keys.
  Future<bool> get hasInstallationProfile async {
    final profile = await _storage.read(key: accountKey);
    return profile != null && profile.isNotEmpty;
  }

  /// The last eight characters of a random installation ID let the admin
  /// locate the account in Billing without exposing its password or token.
  Future<String?> get installationLookupCode async {
    final saved = await _storage.read(key: accountKey);
    if (saved == null) return null;
    try {
      final decoded = jsonDecode(saved);
      final identifier = decoded is Map
          ? decoded['identifier']?.toString()
          : null;
      if (identifier == null ||
          !RegExp(r'^[0-9a-f]{32}$').hasMatch(identifier)) {
        return null;
      }
      return identifier.substring(24);
    } catch (_) {
      return null;
    }
  }

  /// Registration activates the account, not VPN. A paid tariff is required.
  /// Client ID is server-generated and saved securely; password is not saved.
  Future<String> registerEmail({
    required String email,
    required String password,
  }) async {
    final result = await request(
      'POST',
      '/v1/auth/register',
      authenticated: false,
      data: {'email': email.trim(), 'password': password},
    ) as Map;
    final token = result['access_token']?.toString() ?? '';
    final clientId = result['client_id']?.toString() ?? '';
    if (token.isEmpty || !RegExp(r'^KLYX-[A-F0-9]{12}$').hasMatch(clientId)) {
      throw const KlyxApiError('Сервер не повернув дані нового акаунта.');
    }
    await _storage.write(key: tokenKey, value: token);
    if (result['refresh_token'] is String) {
      await _storage.write(
        key: refreshKey,
        value: result['refresh_token'] as String,
      );
    }
    await _storage.write(key: customerIdKey, value: clientId);
    await _storage.delete(key: erasedKey);
    return clientId;
  }

  Future<String?> get storedCustomerId async =>
      await _storage.read(key: customerIdKey);

  Future<List<Map<String, dynamic>>> plans() async {
    final token = await _storage.read(key: tokenKey);
    if (token != null && token.isNotEmpty) {
      try {
        final result = await request(
          'GET',
          '/v1/billing/account-plans',
          authenticated: false,
          extraHeaders: {'Authorization': 'Bearer $token'},
        );
        return (result as List).cast<Map<String, dynamic>>();
      } on KlyxApiError {
        // Public offers remain visible when account billing is unavailable.
        // The server still authorizes any activation or invoice independently.
      }
    }
    final result = await request(
      'GET',
      '/v1/billing/plans',
      authenticated: false,
    );
    return (result as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> dnsMode(String id) async =>
      (await request('GET', '/v1/devices/${Uri.encodeComponent(id)}/dns-mode'))
          as Map<String, dynamic>;
  Future<Map<String, dynamic>> setDnsMode(
    String id,
    bool ads,
    bool trackers,
  ) async => (await request(
    'PUT',
    '/v1/devices/${Uri.encodeComponent(id)}/dns-mode',
    data: {'ads': ads, 'trackers': trackers},
  )) as Map<String, dynamic>;
  Future<Map<String, dynamic>> migrateDnsMode(String id, bool legacy) async =>
      (await request(
        'POST',
        '/v1/devices/${Uri.encodeComponent(id)}/dns-mode/migrate',
        data: {'legacy_shield_requested': legacy},
      )) as Map<String, dynamic>;

  Future<Map<String, dynamic>> billingMe() async =>
      (await request('GET', '/v1/billing/me')) as Map<String, dynamic>;

  Future<List<Map<String, dynamic>>> invoices() async =>
      (await request('GET', '/v1/billing/invoices') as List)
          .cast<Map<String, dynamic>>();

  /// Activates an eligible zero-cost tariff once without an invoice/payment.
  Future<Map<String, dynamic>> activateFreePlan(String planId) async =>
      (await request('POST', '/v1/billing/plans/$planId/activate-free'))
          as Map<String, dynamic>;

  /// The billing checkout creates or reuses the payable order. Never call
  /// the legacy invoice endpoint before this operation.
  Future<Uri> checkout(String planId) async {
    final random = Random.secure();
    final key = List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final result = await request(
      'POST',
      desktopCheckoutPath,
      data: {'plan_id': planId, 'request_key': key},
      extraHeaders: {'Origin': 'https://account.klyx.life'},
    );
    if (result is! Map ||
        result['invoice_id'] is! String ||
        !RegExp(r'^[0-9a-f-]{36}$').hasMatch(result['invoice_id']) ||
        !['wayforpay', 'liqpay'].contains(result['provider'])) {
      throw const KlyxApiError('Не вдалося відкрити оплату.');
    }
    final url = Uri.tryParse(result['payment_url']?.toString() ?? '');
    if (url == null ||
        url.scheme != 'https' ||
        url.authority != 'account.klyx.life' ||
        url.path != '/desktop-payment' ||
        url.hasQuery ||
        !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(url.fragment)) {
      throw const KlyxApiError('Не вдалося відкрити оплату.');
    }
    return url;
  }

  Future<Map<String, dynamic>> createInvoice(String planId) async {
    final bytes = List<int>.generate(24, (_) => Random.secure().nextInt(256));
    final key = base64UrlEncode(bytes).replaceAll('=', '');
    return (await request(
      'POST',
      '/v1/billing/invoices',
      data: {'plan_id': planId},
      extraHeaders: {'Idempotency-Key': key},
    )) as Map<String, dynamic>;
  }

  /// Step 1: request a one-time email code. A generic response does not
  /// reveal whether a customer email exists on the server.
  Future<void> requestPasswordReset(String email) async {
    await request(
      'POST',
      '/v1/auth/password-reset/request',
      authenticated: false,
      data: {'email': email.trim()},
    );
  }

  /// Step 2: verify the eight-digit code and set the new password.
  /// Never persist the code or password; the API revokes all older sessions.
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await request(
      'POST',
      '/v1/auth/password-reset/confirm',
      authenticated: false,
      data: {
        'email': email.trim(),
        'code': code.trim(),
        'new_password': newPassword,
      },
    );
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: refreshKey);
  }

  Future<void> signIn({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const KlyxApiError('Введи електронну пошту та пароль.');
    }
    final result = await request(
      'POST',
      '/v1/auth/login',
      authenticated: false,
      data: {'email': email.trim(), 'password': password},
    );
    await _storage.write(
      key: tokenKey,
      value: (result as Map)['access_token'] as String,
    );
    if (result['refresh_token'] is String) {
      await _storage.write(
        key: refreshKey,
        value: result['refresh_token'] as String,
      );
    } else {
      await _storage.delete(key: refreshKey);
    }
    if (result['client_id'] is String) {
      await _storage.write(
        key: customerIdKey,
        value: result['client_id'] as String,
      );
    } else {
      await _storage.delete(key: customerIdKey);
    }
    await _storage.delete(key: erasedKey);
    // Explicit account login: never persist user-entered password.
  }

  /// Match the mobile client's 32-byte Base64URL installation password.
  static String generateInstallationPassword() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  Future<void> signInInstallation() async {
    if (await accountErased) {
      throw const KlyxApiError(
        'Після видалення акаунта автоматична реєстрація заборонена.',
        410,
      );
    }
    var stored = await _storage.read(key: accountKey);
    if (stored == null) {
      final rnd = Random.secure();
      String randomHex(int length) => List.generate(
        length,
        (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      stored = jsonEncode({
        'identifier': randomHex(16),
        'password': generateInstallationPassword(),
      });
      await _storage.write(key: accountKey, value: stored);
    }
    final body = jsonDecode(stored) as Map<String, dynamic>;
    dynamic result;
    try {
      result = await request(
        'POST',
        '/v1/auth/installation',
        authenticated: false,
        data: body,
      );
    } on KlyxApiError catch (e) {
      // Previous Windows previews generated 64-character hex passwords,
      // whereas the mobile client uses 43-character Base64URL passwords.
      // Only migrate a rejected legacy password, never a valid account.
      final oldPassword = body['password']?.toString() ?? '';
      if (e.status != 422 ||
          !e.message.contains('пароль') ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(oldPassword)) {
        rethrow;
      }
      body['password'] = generateInstallationPassword();
      await _storage.write(key: accountKey, value: jsonEncode(body));
      result = await request(
        'POST',
        '/v1/auth/installation',
        authenticated: false,
        data: body,
      );
    }
    await _storage.write(
      key: tokenKey,
      value: (result as Map)['access_token'] as String,
    );
  }

  Future<Map<String, dynamic>> me() async =>
      (await request('GET', '/v1/me')) as Map<String, dynamic>;

  Future<List<Map<String, dynamic>>> nodes() async =>
      (await request('GET', '/v1/nodes', managedNodeCapability: true) as List)
          .cast<Map<String, dynamic>>();

  Future<Map<String, dynamic>> privateDnsStatus(String id) async =>
      (await request(
        'GET',
        '/v1/devices/${Uri.encodeComponent(id)}/private-dns',
      )) as Map<String, dynamic>;
  Future<Map<String, dynamic>> issuePrivateDns(String id) async =>
      (await request(
        'POST',
        '/v1/devices/${Uri.encodeComponent(id)}/private-dns',
        data: const <String, dynamic>{},
      )) as Map<String, dynamic>;
  Future<void> revokePrivateDns(String id) async {
    final result = await request(
      'DELETE',
      '/v1/devices/${Uri.encodeComponent(id)}/private-dns',
    );
    if (result is! Map || result['revoked'] != true)
      throw StateError('DNS revocation not confirmed');
  }

  Future<List<Map<String, dynamic>>> devices() async =>
      (await request('GET', '/v1/devices') as List)
          .cast<Map<String, dynamic>>();

  Future<void> addDevice(String publicKey) async {
    await request(
      'POST',
      '/v1/devices',
      data: {'label': 'Windows PC', 'public_key': publicKey},
    );
  }

  Future<Object?> enrollMultiHop(String deviceId) => request(
    'POST',
    '/v1/devices/${Uri.encodeComponent(deviceId)}/multihop',
    data: <String, dynamic>{},
  );

  Future<void> enroll(String deviceId, String nodeId) async {
    if (!RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(deviceId) ||
        !RegExp(r'^node-[0-9a-f]{16}$').hasMatch(nodeId)) {
      throw const KlyxApiError('Невірний сервер або пристрій.');
    }
    await request(
      'POST',
      '/v1/devices/${Uri.encodeComponent(deviceId)}/nodes/${Uri.encodeComponent(nodeId)}/enroll',
      data: <String, dynamic>{},
    );
  }

  Future<void> clearErasedAccount() async {
    await _storage.write(key: erasedKey, value: '1');
    await _storage.delete(key: refreshKey);
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: accountKey);
    await _storage.delete(key: customerIdKey);
  }

  Future<void> logout() async {
    final token = await _storage.read(key: refreshKey);
    if (token != null && token.isNotEmpty) {
      try {
        await request(
          'POST',
          '/v1/auth/logout',
          authenticated: false,
          data: {'refresh_token': token},
        );
      } on KlyxApiError {
        // Always terminate the local session even when offline.
      }
    }
    await _storage.delete(key: refreshKey);
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: customerIdKey);
  }

  void dispose() => _client.close();
}
