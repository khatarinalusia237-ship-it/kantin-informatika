import '../services/galat_api.dart';
import '../lokal/sumber_lokal.dart';
import '../services/api_service.dart';
import '../models/hasil_menu.dart';
import 'repo_menu.dart';

class RepositoriMenuApi implements RepositoriMenu {
  static const batasUmurSimpanan = Duration(minutes: 30);

  RepositoriMenuApi({required this._layanan, required this._lokal});

  final LayananApi _layanan;
  final SumberLokalMenu _lokal;

  bool _masihLayak(DateTime? diperbaruiPada) {
    if (diperbaruiPada == null) return false;

    final umur = DateTime.now().difference(diperbaruiPada);
    return umur < batasUmurSimpanan;
  }

  @override
  Future<HasilMenu> ambilMenu() async {
    try {
      final daftar = await _layanan.ambilMenu();
      await _lokal.simpanMenu(daftar);
      return HasilMenu(daftar: daftar, dariCache: false);
    } on GagalJaringan {
      final cadangan = await _lokal.bacaMenu();
      if (cadangan.isEmpty) rethrow;

      return HasilMenu(
        daftar: cadangan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }
  }

  @override
  Stream<HasilMenu> pantauMenu() async* {
    final simpanan = await _lokal.bacaMenu();
    if (simpanan.isNotEmpty) {
      final diperbaruiPada = await _lokal.waktuPembaruan();
      yield HasilMenu(
        daftar: simpanan,
        dariCache: true,
        diperbaruiPada: diperbaruiPada,
      );
      if (_masihLayak(diperbaruiPada)) return;
    }

    try {
      final segar = await _layanan.ambilMenu();
      await _lokal.simpanMenu(segar);
      yield HasilMenu(daftar: segar, dariCache: false);
    } on GagalJaringan {
      if (simpanan.isEmpty) rethrow;
    }
  }
}
