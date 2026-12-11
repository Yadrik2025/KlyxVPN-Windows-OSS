import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/node_latency.dart';

void main() {
  test('Windows ping parser handles English, Ukrainian and Polish output', () {
    expect(NodeLatency.parseWindowsPing('Reply: time=23ms TTL=50'), 23);
    expect(NodeLatency.parseWindowsPing('Ответ: время=48мс'), 48);
    expect(NodeLatency.parseWindowsPing('Odpowiedź: czas<1ms TTL=50'), 1);
    expect(NodeLatency.parseWindowsPing('No response'), isNull);
  });
  test('Best server selection uses measured latency only', () {
    expect(NodeLatency.chooseBestId({}), isNull);
    expect(NodeLatency.chooseBestId({'a': 58, 'b': 14, 'c': 20}), 'b');
  });
  test('Rejects invalid host strings and potential process arguments', () {
    expect(
      NodeLatency.validHost({'endpoint': 'vpn.example.net'}),
      'vpn.example.net',
    );
    expect(NodeLatency.validHost({'endpoint': '-malicious'}), isNull);
    expect(NodeLatency.validHost({'endpoint': 'bad;calc'}), isNull);
  });
}
