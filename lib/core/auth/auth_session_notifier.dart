import 'package:flutter/foundation.dart';

/// Notifier sederhana untuk menyinkronkan status login/logout ke seluruh tab.
class AuthSessionNotifier extends ChangeNotifier {
  int _epoch = 0;

  int get epoch => _epoch;

  void notifyAuthChanged() {
    _epoch++;
    notifyListeners();
  }
}
