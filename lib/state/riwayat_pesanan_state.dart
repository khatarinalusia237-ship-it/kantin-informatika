import 'package:flutter/foundation.dart';

import '../lokal/sumber_lokal_pesanan.dart';
import '../models/item_antrean.dart';

class RiwayatPesananState extends ChangeNotifier {
  RiwayatPesananState({required this._lokal});

  final SumberLokalPesanan _lokal;
  List<ItemAntrean> _pesananMenunggu = const [];
  bool _sedangMemuat = false;
  String? _pesanGalat;

  List<ItemAntrean> get pesananMenunggu => _pesananMenunggu;
  bool get sedangMemuat => _sedangMemuat;
  String? get pesanGalat => _pesanGalat;

  Future<void> muat() async {
    _sedangMemuat = true;
    _pesanGalat = null;
    notifyListeners();

    try {
      _pesananMenunggu = await _lokal.ambilAntreanMenunggu();
    } catch (_) {
      _pesanGalat = 'Riwayat pesanan belum dapat dimuat';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }
}
