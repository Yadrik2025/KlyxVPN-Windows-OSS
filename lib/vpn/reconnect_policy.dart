class ReconnectPolicy {
  static const maxAttempts = 3;
  int attempts = 0;
  DateTime? lastAttempt;
  bool reserve(DateTime now) {
    if (attempts >= maxAttempts) return false;
    final last = lastAttempt;
    if (last != null &&
        now.difference(last) < Duration(seconds: 20 * attempts)) {
      return false;
    }
    attempts++;
    lastAttempt = now;
    return true;
  }

  void reset() {
    attempts = 0;
    lastAttempt = null;
  }
}
