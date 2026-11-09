import 'dart:convert';

/// Location points waiting to be sent. Kept when sending fails (no
/// internet), and saved, so a restart of the service does not lose them.
class LocationBuffer {
  LocationBuffer({this.maxPoints = 5000});

  /// The oldest points are dropped beyond this, so a phone offline for days
  /// does not run out of memory.
  final int maxPoints;

  final List<Map<String, dynamic>> _points = [];

  int get length => _points.length;

  bool get isEmpty => _points.isEmpty;

  void add(Map<String, dynamic> point) {
    _points.add(point);
    final int extra = _points.length - maxPoints;
    if (extra > 0) _points.removeRange(0, extra);
  }

  /// Up to [size] of the oldest points, still in the buffer until
  /// [confirmSent].
  List<Map<String, dynamic>> peek(int size) =>
      List.unmodifiable(_points.take(size));

  /// Removes the first [count] points after the server accepted them.
  void confirmSent(int count) => _points.removeRange(0, count.clamp(0, length));

  String toJsonString() => jsonEncode(_points);

  void restore(String? json) {
    if (json == null || json.isEmpty) return;
    try {
      for (final Object? point in jsonDecode(json) as List<Object?>) {
        if (point is Map<String, dynamic>) add(point);
      }
    } on FormatException {
      // A broken save is dropped rather than stopping the tracking.
    }
  }
}
