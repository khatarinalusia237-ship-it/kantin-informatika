import '../models/menu.dart';
import 'basis_lokal.dart';

class SumberLokalMenu {
  Future<void> simpanMenu(List<Menu> daftar) async {
    final db = await BasisDataLokal.buka();
    final waktu = DateTime.now().millisecondsSinceEpoch;

    final batch = db.batch();
    batch.delete('menu');
    for (final m in daftar) {
      batch.insert('menu', {
        'id': m.id,
        'nama': m.nama,
        'harga': m.harga,
        'kategori': m.kategori,
        'tersedia': m.tersedia ? 1 : 0,
        'catatan': m.catatan,
        'diperbarui_pada': waktu,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<Menu>> bacaMenu() async {
    final db = await BasisDataLokal.buka();
    final baris = await db.query('menu', orderBy: 'kategori, nama');
    return baris.map(_dariBaris).toList();
  }

  Future<DateTime?> waktuPembaruan() async {
    final db = await BasisDataLokal.buka();
    final hasil = await db.query(
      'menu',
      columns: ['diperbarui_pada'],
      limit: 1,
    );
    if (hasil.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      hasil.first['diperbarui_pada'] as int,
    );
  }

  Menu _dariBaris(Map<String, Object?> b) => Menu(
    id: b['id'] as int,
    nama: b['nama'] as String,
    harga: b['harga'] as int,
    kategori: b['kategori'] as String,
    tersedia: (b['tersedia'] as int) == 1,
    catatan: b['catatan'] as String?,
  );
}
