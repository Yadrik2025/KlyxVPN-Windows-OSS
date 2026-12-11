enum ShieldStatus {
  off,
  checking,
  starting,
  localActive,
  vpnConfigured,
  denied,
  failed,
  unverified,
  probeOk,
  reconnect,
}

extension ShieldStatusText on ShieldStatus {
  bool get verified => this == ShieldStatus.localActive;
  String label(String language) {
    final texts = switch (this) {
      ShieldStatus.off => (
        '\u0411\u043b\u043e\u043a\u0443\u0432\u0430\u043d\u043d\u044f \u0440\u0435\u043a\u043b\u0430\u043c\u0438 \u0432\u0438\u043c\u043a\u043d\u0435\u043d\u043e',
        'Ad blocking is off',
        '\u0411\u043b\u043e\u043a\u0438\u0440\u043e\u0432\u043a\u0430 \u0440\u0435\u043a\u043b\u0430\u043c\u044b \u0432\u044b\u043a\u043b\u044e\u0447\u0435\u043d\u0430',
      ),
      ShieldStatus.checking => (
        '\u041f\u0435\u0440\u0435\u0432\u0456\u0440\u044f\u0454\u043c\u043e \u0434\u043e\u0441\u0442\u0443\u043f \u0434\u043e Shield',
        'Checking Shield access',
        '\u041f\u0440\u043e\u0432\u0435\u0440\u044f\u0435\u043c \u0434\u043e\u0441\u0442\u0443\u043f \u043a Shield',
      ),
      ShieldStatus.starting => (
        '\u0410\u043a\u0442\u0438\u0432\u0430\u0446\u0456\u044f \u0437\u0430\u0445\u0438\u0449\u0435\u043d\u043e\u0433\u043e DNS\u2026',
        'Activating encrypted DNS?',
        '\u0410\u043a\u0442\u0438\u0432\u0430\u0446\u0438\u044f \u0437\u0430\u0449\u0438\u0449\u0451\u043d\u043d\u043e\u0433\u043e DNS\u2026',
      ),
      ShieldStatus.localActive => (
        '\u0410\u043a\u0442\u0438\u0432\u043d\u043e \u0431\u0435\u0437 VPN-\u0441\u0435\u0440\u0432\u0435\u0440\u0430',
        'Active without a VPN server',
        '\u0410\u043a\u0442\u0438\u0432\u043d\u043e \u0431\u0435\u0437 VPN-\u0441\u0435\u0440\u0432\u0435\u0440\u0430',
      ),
      ShieldStatus.vpnConfigured => (
        'Shield DNS \u0432\u0438\u0431\u0440\u0430\u043d\u043e \u0434\u043b\u044f VPN',
        'Shield DNS selected for VPN',
        'Shield DNS \u0432\u044b\u0431\u0440\u0430\u043d \u0434\u043b\u044f VPN',
      ),
      ShieldStatus.denied => (
        '\u041f\u043e\u0442\u0440\u0456\u0431\u0435\u043d \u0430\u043a\u0442\u0438\u0432\u043d\u0438\u0439 Trial \u0430\u0431\u043e \u0442\u0430\u0440\u0438\u0444',
        'An active Trial or plan is required',
        '\u041d\u0443\u0436\u0435\u043d \u0430\u043a\u0442\u0438\u0432\u043d\u044b\u0439 Trial \u0438\u043b\u0438 \u0442\u0430\u0440\u0438\u0444',
      ),
      ShieldStatus.failed => (
        'DNS \u043d\u0435\u0434\u043e\u0441\u0442\u0443\u043f\u043d\u0438\u0439. \u0417\u0430\u0445\u0438\u0441\u0442 \u043d\u0435 \u043f\u0456\u0434\u0442\u0432\u0435\u0440\u0434\u0436\u0435\u043d\u043e',
        'DNS unavailable. Protection unverified',
        'DNS \u043d\u0435\u0434\u043e\u0441\u0442\u0443\u043f\u0435\u043d. \u0417\u0430\u0449\u0438\u0442\u0430 \u043d\u0435 \u043f\u043e\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043d\u0430',
      ),
      ShieldStatus.unverified => (
        '\u0421\u0438\u0441\u0442\u0435\u043c\u043d\u0438\u0439 \u0437\u0430\u0445\u0438\u0441\u0442 \u043d\u0435 \u043f\u0456\u0434\u0442\u0432\u0435\u0440\u0434\u0436\u0435\u043d\u043e',
        'System protection unverified',
        '\u0421\u0438\u0441\u0442\u0435\u043c\u043d\u0430\u044f \u0437\u0430\u0449\u0438\u0442\u0430 \u043d\u0435 \u043f\u043e\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043d\u0430',
      ),
      ShieldStatus.probeOk => (
        'DNS \u0434\u043e\u0441\u0442\u0443\u043f\u043d\u0438\u0439; \u0441\u0438\u0441\u0442\u0435\u043c\u043d\u0438\u0439 \u0437\u0430\u0445\u0438\u0441\u0442 \u043d\u0435\u0430\u043a\u0442\u0438\u0432\u043d\u0438\u0439',
        'DNS available; system filtering not active',
        'DNS \u0434\u043e\u0441\u0442\u0443\u043f\u0435\u043d; \u0441\u0438\u0441\u0442\u0435\u043c\u043d\u0430\u044f \u0444\u0438\u043b\u044c\u0442\u0440\u0430\u0446\u0438\u044f \u043d\u0435 \u0430\u043a\u0442\u0438\u0432\u043d\u0430',
      ),
      ShieldStatus.reconnect => (
        'DNS Shield \u0434\u0456\u0454 \u0434\u043e \u043f\u0435\u0440\u0435\u043f\u0456\u0434\u043a\u043b\u044e\u0447\u0435\u043d\u043d\u044f',
        'Shield DNS stays until reconnect',
        'DNS Shield \u0434\u0435\u0439\u0441\u0442\u0432\u0443\u0435\u0442 \u0434\u043e \u043f\u0435\u0440\u0435\u043f\u043e\u0434\u043a\u043b\u044e\u0447\u0435\u043d\u0438\u044f',
      ),
    };
    return language == 'uk'
        ? texts.$1
        : language == 'ru'
        ? texts.$3
        : texts.$2;
  }
}

ShieldStatus shieldStatus({
  required bool requested,
  required bool? access,
  bool busy = false,
  bool localActive = false,
  bool vpnConfigured = false,
  bool failed = false,
  bool probeOk = false,
}) {
  if (access == false) return ShieldStatus.denied;
  if (access == null) return ShieldStatus.checking;
  if (busy) return ShieldStatus.starting;
  if (requested && localActive) return ShieldStatus.localActive;
  if (vpnConfigured)
    return requested ? ShieldStatus.vpnConfigured : ShieldStatus.reconnect;
  if (failed) return ShieldStatus.failed;
  if (!requested) return ShieldStatus.off;
  if (probeOk) return ShieldStatus.probeOk;
  return ShieldStatus.unverified;
}
