import 'package:flutter/foundation.dart';

/// Notifier sederhana untuk menyinkronkan status login/logout dan refresh data ke seluruh tab.
class AuthSessionNotifier extends ChangeNotifier {
  int _epoch = 0;
  int _syncEpoch = 0;

  int get epoch => _epoch;
  int get syncEpoch => _syncEpoch;

  void notifyAuthChanged() {
    _epoch++;
    _syncEpoch++;
    notifyListeners();
  }

  void notifyDataSync() {
    _syncEpoch++;
    notifyListeners();
  }
}
