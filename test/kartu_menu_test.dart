import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/models/menu.dart';
import 'package:kantin_informatika/screens/halaman_menu.dart';

void main() {
  const menuTersedia = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );
  const menuHabis = Menu(
    id: 2,
    nama: 'Soto Ayam',
    harga: 13000,
    kategori: 'makanan',
    tersedia: false,
  );

  testWidgets('KartuMenu menampilkan nama, harga, dan kategori', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: KartuMenu(menu: menuTersedia)),
      ),
    );

    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.textContaining('15.000'), findsOneWidget);
    expect(find.text('makanan'), findsOneWidget);
  });

  testWidgets('KartuMenu menandai menu tidak tersedia sebagai habis', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: KartuMenu(menu: menuHabis)),
      ),
    );

    expect(find.text('Soto Ayam'), findsOneWidget);
    expect(find.text('habis'), findsOneWidget);
  });
}
