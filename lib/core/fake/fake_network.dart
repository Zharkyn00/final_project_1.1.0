import 'package:flutter/foundation.dart';

import 'package:finwise/core/api/api_exception.dart';

/// Shared by every Fake…Repository: a deterministic latency and an
/// "airplane mode" switch, so the offline paths can be shown on the exam
/// machine without touching the Wi-Fi.
class FakeNetwork extends ChangeNotifier {
  FakeNetwork({this.latency = Duration.zero});

  final Duration latency;
  bool _offline = false;

  bool get offline => _offline;

  set offline(bool value) {
    if (value == _offline) return;
    _offline = value;
    notifyListeners();
  }

  Future<void> roundTrip() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (_offline) throw const NoConnectionException();
  }
}
