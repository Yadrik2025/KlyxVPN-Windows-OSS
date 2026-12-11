import 'dart:convert';
import 'dart:io';

/// A full-tunnel profile returned for one authenticated MultiHop device.
class MultiHopProfile {
  MultiHopProfile._(
    this.addressV4,
    this.addressV6,
    this.endpoint,
    this.publicKey,
    this.dns,
  );

  static const preferenceKey = 'klyx.multihop.v1';
  final String addressV4;
  final String addressV6;
  final String endpoint;
  final String publicKey;
  final String dns;

  factory MultiHopProfile.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Invalid MultiHop response');
    }
    final v4 = json['address_v4'];
    final v6 = json['address_v6'];
    final host = json['endpoint'];
    final port = json['port'];
    final publicKey = json['public_key'];
    final dns = json['dns'];
    if (v4 is! String ||
        v6 is! String ||
        !validAddresses(v4, v6) ||
        host is! String ||
        InternetAddress.tryParse(host)?.type != InternetAddressType.IPv4 ||
        port is! int ||
        port < 1 ||
        port > 65535 ||
        publicKey is! String ||
        !RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(publicKey) ||
        base64Decode(publicKey).length != 32 ||
        dns is! String ||
        InternetAddress.tryParse(dns)?.type != InternetAddressType.IPv4) {
      throw const FormatException('Invalid MultiHop profile');
    }
    return MultiHopProfile._(v4, v6, '$host:$port', publicKey, dns);
  }

  static bool validAddresses(String v4, String v6) {
    final match = RegExp(r'^10\.172\.0\.(\d{1,3})/32$').firstMatch(v4);
    if (match == null) return false;
    final host = int.parse(match.group(1)!);
    return host >= 2 &&
        host <= 254 &&
        v4 == '10.172.0.$host/32' &&
        v6 == 'fd80:3::${host.toRadixString(16)}/128';
  }
}
