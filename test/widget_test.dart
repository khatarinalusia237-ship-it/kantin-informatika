import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kantin_informatika/state/data_dummy.dart';
import 'package:kantin_informatika/screens/form_pesanan.dart';
import 'package:kantin_informatika/state/keranjang_state.dart';
import 'package:kantin_informatika/services/api_service.dart';
import 'package:kantin_informatika/main.dart';
import 'package:kantin_informatika/state/menu_state.dart';
import 'package:kantin_informatika/models/menu.dart';
import 'package:kantin_informatika/state/navigasi_state.dart';
import 'package:kantin_informatika/lokal/sumber_lokal_pesanan.dart';
import 'package:kantin_informatika/models/draft_pesanan.dart';
import 'package:kantin_informatika/models/item_antrean.dart';
import 'package:kantin_informatika/repositori/repositori_pesanan.dart';
import 'package:kantin_informatika/repositori/repositori_pesanan_api.dart';
import 'package:kantin_informatika/state/riwayat_pesanan_state.dart';
import 'package:provider/provider.dart';

class SumberLokalPesananPalsu extends SumberLokalPesanan {
  final List<ItemAntrean> _antrean = [];

  @override
  Future<void> antrekan({
    required String kunci,
    required DraftPesanan draft,
  }) async {
    _antrean.add(
      ItemAntrean(
        id: _antrean.length + 1,
        kunciIdempoten: kunci,
        draft: draft,
        percobaan: 0,
        dibuatPada: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<ItemAntrean>> ambilAntreanMenunggu() async => _antrean;
}

Future<void> pumpKantin(
  WidgetTester tester, {
  http.Client? client,
  SumberLokalPesanan? lokalPesanan,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KeranjangState()),
        Provider<LayananApi>(
          create: (_) => LayananApi(
            client:
                client ??
                MockClient((request) async {
                  if (request.url.path == '/api/pesanan') {
                    final draft =
                        jsonDecode(request.body) as Map<String, dynamic>;
                    return http.Response(
                      jsonEncode({
                        'status': 'berhasil',
                        'message': 'Pesanan berhasil dibuat',
                        'data': {
                          'id': 1,
                          'nama_pembeli': draft['nama_pembeli'],
                          'total': 15000,
                          'item': draft['item'],
                        },
                      }),
                      201,
                      headers: {'content-type': 'application/json'},
                    );
                  }

                  if (request.url.path == '/api/menu') {
                    return http.Response(
                      jsonEncode({
                        'status': 'berhasil',
                        'message': 'Data menu berhasil diambil',
                        'data': muatMenuBanyak()
                            .map(
                              (menu) => {
                                'id': menu.id,
                                'nama': menu.nama,
                                'harga': menu.harga,
                                'kategori': menu.kategori,
                                'tersedia': menu.tersedia,
                                'catatan': menu.catatan,
                              },
                            )
                            .toList(),
                      }),
                      200,
                      headers: {'content-type': 'application/json'},
                    );
                  }

                  return http.Response('Not found', 404);
                }),
          ),
          dispose: (_, layananApi) => layananApi.close(),
        ),
        Provider<SumberLokalPesanan>(
          create: (_) => lokalPesanan ?? SumberLokalPesanan(),
        ),
        Provider<RepositoriPesanan>(
          create: (context) => RepositoriPesananApi(
            layanan: context.read<LayananApi>(),
            lokal: context.read<SumberLokalPesanan>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RiwayatPesananState(lokal: context.read<SumberLokalPesanan>()),
        ),
        ChangeNotifierProvider(
          create: (context) => MenuState(
            muatSaatDibuat: true,
            layananApi: context.read<LayananApi>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => NavigasiState()),
      ],
      child: const AplikasiKantin(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('formatRupiah memisahkan ribuan dengan titik', () {
    expect(formatRupiah(5000), 'Rp5.000');
    expect(formatRupiah(15000), 'Rp15.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
  });

  test('memuat data JSON sesuai kontrak Menu', () {
    final menu = muatMenuDummy();

    expect(menu, hasLength(3));
    expect(menu.first.id, 1);
    expect(menu.first.nama, 'Nasi Goreng');
    expect(menu[1].kategori, 'minuman');
    expect(menu[1].catatan, isNull);
    expect(menu.last.tersedia, isFalse);
  });

  test('membuat 60 menu dengan id unik', () {
    final menu = muatMenuBanyak();

    expect(menu, hasLength(60));
    expect(menu.first.nama, 'Nasi Goreng 1');
    expect(menu.last.nama, 'Soto Ayam 20');
    expect(menu.map((item) => item.id).toSet(), hasLength(60));
  });

  testWidgets('keadaan awal dan memuat menampilkan indikator', (tester) async {
    final respons = Completer<http.Response>();
    final klien = MockClient((_) => respons.future);
    late MenuState menuState;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => KeranjangState()),
          Provider<LayananApi>(
            create: (_) => LayananApi(client: klien),
            dispose: (_, layananApi) => layananApi.close(),
          ),
          Provider<SumberLokalPesanan>(create: (_) => SumberLokalPesanan()),
          ChangeNotifierProvider(
            create: (context) =>
                RiwayatPesananState(lokal: context.read<SumberLokalPesanan>()),
          ),
          ChangeNotifierProvider(
            create: (context) =>
                menuState = MenuState(layananApi: context.read<LayananApi>()),
          ),
          ChangeNotifierProvider(create: (_) => NavigasiState()),
        ],
        child: const AplikasiKantin(),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Terjadi kesalahan'), findsNothing);
    expect(find.text('Belum ada menu hari ini'), findsNothing);

    final pemuatan = menuState.muatDariServer();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    respons.complete(
      http.Response(
        jsonEncode({
          'status': 'berhasil',
          'message': 'Data menu berhasil diambil',
          'data': <dynamic>[],
        }),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );
    await pemuatan;
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Belum ada menu hari ini'), findsOneWidget);
    expect(find.text('Terjadi kesalahan'), findsNothing);
  });

  testWidgets('galat server bisa dicoba lagi hingga menu tampil', (
    tester,
  ) async {
    var jumlahPermintaan = 0;
    final klien = MockClient((_) async {
      jumlahPermintaan++;
      if (jumlahPermintaan == 1) {
        return http.Response(
          jsonEncode({'status': 'gagal', 'message': 'Server bermasalah'}),
          503,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response(
        jsonEncode({
          'status': 'berhasil',
          'message': 'Data menu berhasil diambil',
          'data': [
            {
              'id': 42,
              'nama': 'Nasi Goreng',
              'harga': 15000,
              'kategori': 'makanan',
              'tersedia': true,
              'catatan': null,
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    await pumpKantin(tester, client: klien);

    expect(find.text('Ada gangguan di server kami (503)'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('Belum ada menu hari ini'), findsNothing);
    expect(find.text('0 menu tersedia'), findsOneWidget);
    expect(find.text('Total Rp0'), findsOneWidget);
    expect(find.text('Nasi Goreng 1'), findsNothing);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(jumlahPermintaan, 2);
    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.text('Coba lagi'), findsNothing);
    expect(find.text('Belum ada menu hari ini'), findsNothing);
  });

  testWidgets('pencarian menyaring daftar dan memulihkan semua menu', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpKantin(tester);

    expect(find.text('Menu Kantin'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Nasi Goreng 1'), findsOneWidget);
    expect(find.text('Es Teh Manis 1'), findsOneWidget);
    expect(find.text('40 menu tersedia'), findsOneWidget);
    expect(find.text('Total Rp400.000'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final field = find.byType(TextField);
    await tester.enterText(field, 'es');
    await tester.pump();
    expect(find.text('Es Teh Manis 1'), findsOneWidget);
    expect(find.text('Nasi Goreng 1'), findsNothing);

    await tester.enterText(field, 'nasi');
    await tester.pump();
    expect(find.text('Nasi Goreng 1'), findsOneWidget);
    expect(find.text('Es Teh Manis 1'), findsNothing);

    await tester.enterText(field, 'pizza');
    await tester.pump();
    expect(find.text('Menu tidak ditemukan'), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
    expect(find.byTooltip('Bersihkan pencarian'), findsOneWidget);

    await tester.tap(find.byTooltip('Bersihkan pencarian'));
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.byTooltip('Bersihkan pencarian'), findsNothing);
    expect(find.text('Menu tidak ditemukan'), findsNothing);
    expect(find.text('Nasi Goreng 1'), findsOneWidget);
    expect(find.text('Es Teh Manis 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tema memakai hitam dengan aksen pink menyala', (tester) async {
    await pumpKantin(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final card = tester.widget<Card>(find.byType(Card).first);
    final icon = tester.widget<Icon>(find.byIcon(Icons.restaurant).first);
    final summary = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('Total Rp400.000'),
            matching: find.byType(Container),
          )
          .first,
    );

    expect(app.theme!.scaffoldBackgroundColor, Colors.transparent);
    expect(card.color, warnaPanel.withAlpha(220));
    expect(icon.color, warnaPink);
    expect((summary.decoration! as BoxDecoration).color, warnaPanel);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pencarian mengabaikan kapital dan spasi tepi', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpKantin(tester);
    await tester.enterText(find.byType(TextField), '  ES  ');
    await tester.pump();

    expect(find.byType(KartuMenu), findsAtLeastNWidgets(1));
    expect(find.text('Es Teh Manis 1'), findsOneWidget);
    expect(find.text('Nasi Goreng 1'), findsNothing);
    expect(find.text('Soto Ayam 1'), findsNothing);
    expect(find.text('40 menu tersedia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pencarian kategori dan chip bekerja bersamaan', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpKantin(tester);
    final field = find.byType(TextField);

    await tester.enterText(field, 'MINUMAN');
    await tester.pump();
    expect(find.text('Es Teh Manis 1'), findsOneWidget);
    expect(find.text('Nasi Goreng 1'), findsNothing);

    await tester.tap(find.text('Makanan'));
    await tester.pump();
    expect(find.text('Menu tidak ditemukan'), findsOneWidget);

    await tester.tap(find.byTooltip('Bersihkan pencarian'));
    await tester.pump();
    expect(find.text('Nasi Goreng 1'), findsOneWidget);
    expect(find.text('Es Teh Manis 1'), findsNothing);

    await tester.tap(find.text('Semua'));
    await tester.pump();
    expect(find.text('Nasi Goreng 1'), findsOneWidget);
    expect(find.text('Es Teh Manis 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('form memvalidasi nama dan jumlah porsi sebelum menyimpan', (
    tester,
  ) async {
    await pumpKantin(tester);
    await tester.tap(find.text('Nasi Goreng 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah melalui form'));
    await tester.pumpAndSettle();

    expect(find.byType(FormPesanan), findsOneWidget);

    Future<void> tekanPesan() async {
      await tester.tap(find.text('Kirim pesanan'));
      await tester.pumpAndSettle();
    }

    await tekanPesan();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Jumlah porsi wajib lu isi'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('nama-pemesan')), 'Ad');
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), 'dua');
    await tekanPesan();
    expect(find.text('Nama minimal 3 huruf'), findsOneWidget);
    expect(find.text('Isi dengan angka saja'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('nama-pemesan')), '   ');
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '0');
    await tekanPesan();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Pesanan 1 sampai 10 porsi'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('nama-pemesan')),
      'Budi Santoso',
    );
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '15');
    await tekanPesan();
    expect(find.text('Pesanan 1 sampai 10 porsi'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '');
    await tekanPesan();
    expect(find.text('Jumlah porsi wajib lu isi'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '3');
    await tekanPesan();
    expect(find.text('Di keranjang: 3 porsi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nama kosong tidak dikirim ke server atau masuk antrean', (
    tester,
  ) async {
    var jumlahKirimPesanan = 0;
    final klien = MockClient((request) async {
      if (request.url.path == '/api/pesanan') {
        jumlahKirimPesanan++;
        return http.Response(
          jsonEncode({'message': 'Nama pembeli wajib diisi'}),
          422,
        );
      }

      if (request.url.path == '/api/menu') {
        return http.Response(
          jsonEncode({
            'status': 'berhasil',
            'message': 'Data menu berhasil diambil',
            'data': [
              {
                'id': 42,
                'nama': 'Nasi Goreng',
                'harga': 15000,
                'kategori': 'makanan',
                'tersedia': true,
                'catatan': null,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response('Not found', 404);
    });

    await pumpKantin(tester, client: klien);
    await tester.tap(find.text('Nasi Goreng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah melalui form'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '1');
    await tester.tap(find.text('Kirim pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(jumlahKirimPesanan, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pesanan offline dari form muncul di riwayat sebagai menunggu', (
    tester,
  ) async {
    final lokal = SumberLokalPesananPalsu();
    final klien = MockClient((request) async {
      if (request.url.path == '/api/pesanan') {
        throw const SocketException('Server mati');
      }

      if (request.url.path == '/api/menu') {
        return http.Response(
          jsonEncode({
            'status': 'berhasil',
            'message': 'Data menu berhasil diambil',
            'data': [
              {
                'id': 42,
                'nama': 'Nasi Goreng',
                'harga': 15000,
                'kategori': 'makanan',
                'tersedia': true,
                'catatan': null,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response('Not found', 404);
    });

    await pumpKantin(tester, client: klien, lokalPesanan: lokal);
    await tester.tap(find.text('Nasi Goreng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah melalui form'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('nama-pemesan')), 'Budi');
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '1');
    await tester.tap(find.text('Kirim pesanan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Pesanan menunggu terkirim. Lihat tab Riwayat.'),
      findsOneWidget,
    );
    expect(find.text('Di keranjang: 0 porsi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Budi · 1 item'), findsOneWidget);
    expect(find.text('Menunggu terkirim'), findsOneWidget);
    expect(
      find.textContaining('Nomor pesanan diberikan server'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('galat validasi server tampil di bawah kolom nama', (
    tester,
  ) async {
    final klien = MockClient((request) async {
      if (request.url.path == '/api/menu') {
        return http.Response(
          jsonEncode({
            'status': 'berhasil',
            'message': 'Data menu berhasil diambil',
            'data': [
              {
                'id': 42,
                'nama': 'Nasi Goreng',
                'harga': 15000,
                'kategori': 'makanan',
                'tersedia': true,
                'catatan': null,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response(
        jsonEncode({
          'status': 'gagal',
          'message': 'Data yang dikirim tidak sah',
          'errors': {
            'nama_pembeli': ['Nama pembeli wajib diisi oleh server'],
          },
        }),
        422,
        headers: {'content-type': 'application/json'},
      );
    });

    await pumpKantin(tester, client: klien);
    await tester.tap(find.text('Nasi Goreng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah melalui form'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('nama-pemesan')), 'Budi');
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '1');
    await tester.tap(find.text('Kirim pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Nama pembeli wajib diisi oleh server'), findsOneWidget);
    expect(find.text('Data yang dikirim tidak sah'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kartu memilih susunan sempit dan lebar sesuai breakpoint', (
    tester,
  ) async {
    final menu = muatMenuDummy().first;
    await tester.binding.setSurfaceSize(const Size(320, 700));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: KartuMenu(menu: menu)),
      ),
    );
    expect(find.byKey(const ValueKey('detail-ringkas')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(430, 700));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: KartuMenu(menu: menu)),
      ),
    );
    expect(find.byKey(const ValueKey('detail-lebar')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('nama panjang terpotong dan harga tetap muat', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const longName = 'Nasi Goreng Spesial Telur Mata Sapi Plus Kerupuk';
    final longMenu = Menu(
      id: 9,
      nama: longName,
      harga: 15000,
      kategori: 'makanan',
      tersedia: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: KartuMenu(menu: longMenu)),
      ),
    );

    expect(find.text(longName), findsOneWidget);
    expect(find.text('Rp15.000'), findsOneWidget);

    final longNameWidget = tester.widget<Text>(find.text(longName));
    expect(longNameWidget.maxLines, 1);
    expect(longNameWidget.overflow, TextOverflow.ellipsis);

    expect(tester.takeException(), isNull);
  });

  testWidgets('porsi bertambah dan tidak berkurang di bawah satu', (
    tester,
  ) async {
    await pumpKantin(tester);

    expect(find.text('Porsi: 1'), findsOneWidget);

    final addButton = find.byTooltip('Tambah porsi');
    await tester.tap(addButton);
    await tester.tap(addButton);
    await tester.tap(addButton);
    await tester.pump();
    expect(find.text('Porsi: 4'), findsOneWidget);

    final removeButton = find.byTooltip('Kurangi porsi');
    await tester.tap(removeButton);
    await tester.tap(removeButton);
    await tester.tap(removeButton);
    await tester.tap(removeButton);
    await tester.pump();
    expect(find.text('Porsi: 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pesanan tersimpan dan terlihat pada tab keranjang', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpKantin(tester);
    await tester.tap(find.text('Nasi Goreng 1'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah melalui form'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('nama-pemesan')), 'Ayu');
    await tester.enterText(find.byKey(const ValueKey('jumlah-porsi')), '3');
    await tester.tap(find.text('Kirim pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Di keranjang: 3 porsi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keranjang'));
    await tester.pumpAndSettle();

    expect(find.text('Nasi Goreng 1'), findsOneWidget);
    expect(find.text('3 porsi × Rp15000'), findsOneWidget);
    expect(find.text('Subtotal: Rp45000'), findsOneWidget);
    expect(find.textContaining('Total: Rp45000'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah Nasi Goreng 1'));
    await tester.pump();
    expect(find.text('4 porsi × Rp15000'), findsOneWidget);
    expect(find.text('Subtotal: Rp60000'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byTooltip('Kurangi Nasi Goreng 1'));
    await tester.pump();
    expect(find.text('3 porsi × Rp15000'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nasi Goreng 1'));
    await tester.pumpAndSettle();
    expect(find.text('Di keranjang: 3 porsi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('membatalkan form tidak menambahkan item ke keranjang', (
    tester,
  ) async {
    await pumpKantin(tester);
    await tester.tap(find.text('Nasi Goreng 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah melalui form'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Di keranjang: 0 porsi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang masih kosong'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wallpaper kantin tampil di belakang halaman aplikasi', (
    tester,
  ) async {
    await pumpKantin(tester);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/wallpaper_kantin.jpg',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
