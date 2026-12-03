import 'package:flutter/foundation.dart';

class PemilihPorsiState extends ChangeNotifier {
  int _quantity = 1;

  int get quantity => _quantity;

  void increment() {
    _quantity++;
    notifyListeners();
  }

  void decrement() {
    if (_quantity == 1) return;
    _quantity--;
    notifyListeners();
  }
}
