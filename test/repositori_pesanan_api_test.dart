import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kantin_informatika/lokal/sumber_lokal_pesanan.dart';
import 'package:kantin_informatika/models/draft_pesanan.dart';
import 'package:kantin_informatika/models/item_antrean.dart';
import 'package:kantin_informatika/repositori/repositori_pesanan_api.dart';
import 'package:kantin_informatika/screens/halaman_riwayat_pesanan.dart';
import 'package:kantin_informatika/services/api_service.dart';
import 'package:kantin_informatika/services/galat_api.dart';
import 'package:kantin_informatika/state/riwayat_pesanan_state.dart';
import 'package:provider/provider.dart';

class _SumberLokalPalsu extends SumberLokalPesanan {
  final List<ItemAntrean> items = [];
  int jumlahAntrean = 0;

  @override
  Future<void> antrekan({
    required String kunci,
    required DraftPesanan draft,
  }) async {
    jumlahAntrean++;
    items.add(
      ItemAntrean(
        id: items.length + 1,
        kunciIdempoten: kunci,
        draft: draft,
        percobaan: 0,
        dibuatPada: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<ItemAntrean>> ambilAntreanMenunggu() async => items;
}

void main() {
  test('pesanan tanpa nama ditolak sebelum masuk antrean', () async {
    var jumlahPermintaan = 0;
    final lokal = _SumberLokalPalsu();
    final layanan = LayananApi(
      client: MockClient((_) async {
        jumlahPermintaan++;
        return http.Response(
          jsonEncode({'message': 'Nama pembeli wajib diisi'}),
          422,
        );
      }),
    );
    addTearDown(layanan.close);
    final repositori = RepositoriPesananApi(layanan: layanan, lokal: lokal);

    await expectLater(
      repositori.buatPesanan(const DraftPesanan(namaPembeli: ' ', item: [])),
      throwsA(isA<GagalValidasi>()),
    );

    expect(jumlahPermintaan, 0);
    expect(lokal.jumlahAntrean, 0);
    expect(lokal.items, isEmpty);
  });

  test('galat server tidak dimasukkan ke antrean', () async {
    final lokal = _SumberLokalPalsu();
    final layanan = LayananApi(
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode({'message': 'Server bermasalah'}), 503),
      ),
    );
    addTearDown(layanan.close);
    final repositori = RepositoriPesananApi(layanan: layanan, lokal: lokal);

    await expectLater(
      repositori.buatPesanan(
        const DraftPesanan(
          namaPembeli: 'Budi',
          item: [ItemDraft(menuId: 7, porsi: 1)],
        ),
      ),
      throwsA(isA<GagalServer>()),
    );

    expect(lokal.jumlahAntrean, 0);
    expect(lokal.items, isEmpty);
  });

  test('penolakan validasi server tidak dimasukkan ke antrean', () async {
    final lokal = _SumberLokalPalsu();
    final layanan = LayananApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'message': 'Data tidak sah',
            'errors': {
              'nama_pembeli': ['Nama pembeli wajib diisi'],
            },
          }),
          422,
        ),
      ),
    );
    addTearDown(layanan.close);
    final repositori = RepositoriPesananApi(layanan: layanan, lokal: lokal);

    await expectLater(
      repositori.buatPesanan(
        const DraftPesanan(
          namaPembeli: 'Budi',
          item: [ItemDraft(menuId: 7, porsi: 1)],
        ),
      ),
      throwsA(isA<GagalValidasi>()),
    );

    expect(lokal.jumlahAntrean, 0);
    expect(lokal.items, isEmpty);
  });

  testWidgets(
    'galat jaringan mengantrekan pesanan dan menampilkannya di riwayat',
    (tester) async {
      final lokal = _SumberLokalPalsu();
      final layanan = LayananApi(
        client: MockClient((_) async {
          throw const SocketException('No connection');
        }),
      );
      addTearDown(layanan.close);
      final repositori = RepositoriPesananApi(layanan: layanan, lokal: lokal);
      final hasil = await repositori.buatPesanan(
        const DraftPesanan(
          namaPembeli: 'Budi',
          item: [ItemDraft(menuId: 7, porsi: 1)],
        ),
      );
      final state = RiwayatPesananState(lokal: lokal);
      addTearDown(state.dispose);
      await state.muat();

      expect(hasil.diantrekan, isTrue);
      expect(lokal.jumlahAntrean, 1);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: const MaterialApp(home: HalamanRiwayatPesanan()),
        ),
      );

      expect(find.text('Budi · 1 item'), findsOneWidget);
      expect(find.text('Menunggu terkirim'), findsOneWidget);
      expect(
        find.text('Nomor pesanan diberikan server setelah pesanan diterima.'),
        findsOneWidget,
      );
      expect(find.textContaining('No.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
