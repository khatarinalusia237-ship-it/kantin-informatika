import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/logika/hitung.dart';
import 'package:kantin_informatika/models/item_keranjang.dart';
import 'package:kantin_informatika/models/menu.dart';

void main() {
  const nasi = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );
  const esTeh = Menu(
    id: 2,
    nama: 'Es Teh',
    harga: 4000,
    kategori: 'minuman',
    tersedia: true,
  );
  const soto = Menu(
    id: 3,
    nama: 'Soto Ayam',
    harga: 13000,
    kategori: 'makanan',
    tersedia: true,
  );
  const isi = [
    ItemKeranjang(menu: nasi, jumlah: 2),
    ItemKeranjang(menu: esTeh, jumlah: 1),
  ];

  group('hitungTotal', () {
    test('mengalikan harga dengan jumlah setiap item', () {
      expect(hitungTotal(isi), 34000);
    });

    test('ongkir ikut dijumlahkan', () {
      expect(hitungTotal(isi, ongkir: 5000), 39000);
    });

    test('keranjang kosong bernilai nol', () {
      expect(hitungTotal([]), 0);
    });

    test('menghitung tiga porsi soto ayam', () {
      expect(hitungTotal(const [ItemKeranjang(menu: soto, jumlah: 3)]), 39000);
    });
  });
}
