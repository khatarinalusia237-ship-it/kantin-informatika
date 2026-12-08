import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/state/keranjang_state.dart';
import 'package:kantin_informatika/models/menu.dart';

void main() {
  const nasi = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );

  const teh = Menu(
    id: 2,
    nama: 'Es Teh Manis',
    harga: 5000,
    kategori: 'minuman',
    tersedia: true,
  );

  const sotoHabis = Menu(
    id: 3,
    nama: 'Soto Ayam',
    harga: 17000,
    kategori: 'makanan',
    tersedia: false,
  );

  late KeranjangState state;

  setUp(() => state = KeranjangState());

  tearDown(() => state.dispose());

  test('menu yang sama digabung dan total selalu mengikuti isi', () {
    expect(state.tambah(nasi, jumlah: 2), isNull);
    expect(state.tambah(nasi), isNull);
    expect(state.tambah(teh), isNull);
    expect(state.jumlahJenis, 2);
    expect(state.jumlahUntuk(1), 3);
    expect(state.totalPorsi, 4);
    expect(state.totalHarga, 50000);
  });

  test('masukan tidak sah tidak mengubah data atau mengirim notifikasi', () {
    var notifikasi = 0;
    state.addListener(() => notifikasi++);

    expect(state.tambah(nasi, jumlah: 0), isNotNull);
    expect(state.tambah(nasi, jumlah: -1), isNotNull);
    expect(state.tambah(nasi, jumlah: 11), isNotNull);
    expect(state.tambah(sotoHabis), isNotNull);
    expect(state.items, isEmpty);
    expect(notifikasi, 0);

    expect(state.tambah(nasi, jumlah: 10), isNull);
    expect(state.tambah(nasi), isNotNull);
    expect(state.jumlahUntuk(1), 10);
    expect(notifikasi, 1);
  });

  test('kurangi menghapus porsi terakhir; operasi tanpa perubahan aman', () {
    state.tambah(nasi, jumlah: 2);
    state.kurangi(1);
    expect(state.jumlahUntuk(1), 1);

    state.kurangi(1);
    state.kurangi(999);
    state.hapus(999);
    expect(state.items, isEmpty);
    expect(state.totalHarga, 0);

    state.tambah(nasi);
    state.tambah(teh);
    state.hapus(1);
    expect(state.totalHarga, 5000);

    state.kosongkan();
    state.kosongkan();
    expect(state.totalPorsi, 0);
    expect(state.totalHarga, 0);
  });

  test('UI tidak dapat memutasi koleksi dan snapshot lama tetap utuh', () {
    state.tambah(nasi);
    final snapshot = state.items;

    expect(() => snapshot.clear(), throwsUnsupportedError);

    state.tambah(nasi);
    expect(snapshot.single.jumlah, 1);
    expect(state.items.single.jumlah, 2);
  });
}
