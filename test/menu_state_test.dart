import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/models/hasil_menu.dart';
import 'package:kantin_informatika/models/menu.dart';
import 'package:kantin_informatika/repositori/repo_menu.dart';
import 'package:kantin_informatika/state/menu_state.dart';

class RepositoriMenuPalsu implements RepositoriMenu {
  RepositoriMenuPalsu({required this.hasil});

  final HasilMenu hasil;

  @override
  Future<HasilMenu> ambilMenu() async => hasil;

  @override
  Stream<HasilMenu> pantauMenu() async* {
    yield hasil;
  }
}

void main() {
  const menuServer = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );
  const menuSimpanan = Menu(
    id: 2,
    nama: 'Soto Ayam',
    harga: 13000,
    kategori: 'makanan',
    tersedia: true,
  );

  test('hasil dari server ditampilkan sebagai menu terbaru', () async {
    final state = MenuState(
      repositori: RepositoriMenuPalsu(
        hasil: const HasilMenu(daftar: [menuServer], dariCache: false),
      ),
    );
    addTearDown(state.dispose);

    await state.muatDariServer();

    expect(state.menus.single.nama, 'Nasi Goreng');
    expect(state.dariCache, isFalse);
    expect(state.keadaan, KeadaanMuatMenu.berhasil);
  });

  test('hasil simpanan tetap ditampilkan saat server gagal', () async {
    final state = MenuState(
      repositori: RepositoriMenuPalsu(
        hasil: HasilMenu(
          daftar: const [menuSimpanan],
          dariCache: true,
          diperbaruiPada: DateTime(2026, 12, 9, 10, 35),
        ),
      ),
    );
    addTearDown(state.dispose);

    await state.muatDariServer();

    expect(state.menus.single.nama, 'Soto Ayam');
    expect(state.dariCache, isTrue);
    expect(state.keadaan, KeadaanMuatMenu.berhasil);
  });
}
