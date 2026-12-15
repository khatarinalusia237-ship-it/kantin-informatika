import '../services/kunci_idempoten.dart';
import '../lokal/sumber_lokal_pesanan.dart';
import '../models/draft_pesanan.dart';
import '../models/hasil_kirim.dart';
import '../services/galat_api.dart';
import '../services/api_service.dart';
import 'repositori_pesanan.dart';

class RepositoriPesananApi implements RepositoriPesanan {
  RepositoriPesananApi({required this._layanan, required this._lokal});

  final LayananApi _layanan;
  final SumberLokalPesanan _lokal;

  @override
  Future<HasilKirim> buatPesanan(DraftPesanan draft) async {
    if (draft.namaPembeli.trim().isEmpty) {
      throw GagalValidasi({
        'nama_pembeli': ['Nama wajib diisi'],
      });
    }

    final kunci = buatKunciIdempoten();

    try {
      final pesanan = await _layanan.kirimPesanan(draft, kunciIdempoten: kunci);
      return HasilKirim.terkirim(pesanan);
    } on GagalJaringan {
      await _lokal.antrekan(kunci: kunci, draft: draft);
      return HasilKirim.diantrekan();
    }

    // GagalValidasi, GagalKonflik, GagalServer sengaja TIDAK
    // ditangkap: data yang salah tidak jadi benar karena
    // dikirim ulang nanti.
  }
}
