import '../models/draft_pesanan.dart';
import '../models/hasil_kirim.dart';

abstract interface class RepositoriPesanan {
  Future<HasilKirim> buatPesanan(DraftPesanan draft);
}
