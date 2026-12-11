/// ICMP is a latency estimate, not a throughput or security measurement.
enum ConnectionQuality {
  excellent('Відмінна'),
  good('Хороша'),
  fair('Задовільна'),
  poor('Слабка'),
  unknown('Невідома');

  const ConnectionQuality(this.label);
  final String label;

  static ConnectionQuality fromLatency(
    int? milliseconds, {
    bool stale = false,
  }) {
    if (stale || milliseconds == null || milliseconds < 0) return unknown;
    if (milliseconds < 60) return excellent;
    if (milliseconds < 120) return good;
    if (milliseconds < 200) return fair;
    return poor;
  }
}
