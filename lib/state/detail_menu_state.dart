import 'package:flutter/foundation.dart';

class DetailMenuState extends ChangeNotifier {
  bool _isOpeningOrderForm = false;

  bool get isOpeningOrderForm => _isOpeningOrderForm;

  bool beginOpeningOrderForm() {
    if (_isOpeningOrderForm) return false;
    _isOpeningOrderForm = true;
    notifyListeners();
    return true;
  }

  void finishOpeningOrderForm() {
    if (!_isOpeningOrderForm) return;
    _isOpeningOrderForm = false;
    notifyListeners();
  }
}
