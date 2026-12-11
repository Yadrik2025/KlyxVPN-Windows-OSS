import 'package:flutter/foundation.dart';

typedef DnsRead = Future<Map<String, dynamic>> Function(String id);
typedef DnsWrite = Future<Map<String, dynamic>> Function(String id, bool ads, bool trackers);
typedef DnsMigrate = Future<Map<String, dynamic>> Function(String id, bool legacy);

/// Stores desired settings only; never changes the active tunnel.
class DnsPreferences extends ChangeNotifier {
  DnsPreferences(this.read, this.write, this.migrate);
  final DnsRead read;
  final DnsWrite write;
  final DnsMigrate migrate;
  String? _device;
  int _revision = 0;
  bool _disposed = false;
  bool busy = false;
  bool failed = false;
  Map<String, dynamic>? state;
  bool get ads => state?['ads_requested'] == true;
  bool get trackers => state?['trackers_requested'] == true;
  bool get adsAllowed => state?['ads_allowed'] == true;
  bool get trackersAllowed => state?['trackers_allowed'] == true;
  void clear() {
    _revision++;
    _device = null;
    state = null;
    busy = false;
    failed = false;
    if (!_disposed) notifyListeners();
  }
  bool _current(int rev) => !_disposed && rev == _revision;
  Future<void> bind(String id, bool? legacy) async {
    if (_disposed || id.isEmpty) return;
    if (_device == id && busy) return;
    final rev = ++_revision;
    _device = id;
    state = null;
    busy = true;
    failed = false;
    notifyListeners();
    try {
      var result = await read(id);
      if (!_current(rev)) return;
      if (result['configured'] == false && legacy != null) {
        result = await migrate(id, legacy);
      }
      if (_current(rev)) state = result;
    } catch (_) {
      if (_current(rev)) failed = true;
    } finally {
      if (_current(rev)) {
        busy = false;
        notifyListeners();
      }
    }
  }
  Future<void> change({bool? ads, bool? trackers}) async {
    final id = _device;
    if (_disposed || id == null || busy || state == null) return;
    final a = ads ?? this.ads;
    final t = trackers ?? this.trackers;
    if ((a && !adsAllowed) || (t && !trackersAllowed)) return;
    final rev = ++_revision;
    busy = true;
    failed = false;
    notifyListeners();
    try {
      final result = await write(id, a, t);
      if (_current(rev)) state = result;
    } catch (_) {
      if (_current(rev)) {
        state = null;
        failed = true;
      }
    } finally {
      if (_current(rev)) {
        busy = false;
        notifyListeners();
      }
    }
  }
  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
