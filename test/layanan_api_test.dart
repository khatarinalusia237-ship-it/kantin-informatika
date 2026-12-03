import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kantin_informatika/draft_pesanan.dart';
import 'package:kantin_informatika/galat_api.dart';
import 'package:kantin_informatika/layanan_api.dart';

void main() {
  test('ambilMenu mengurai bentuk kontrak backend kantin', () async {
    final api = LayananApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'status': 'berhasil',
            'message': 'Data menu berhasil diambil',
            'data': [
              {
                'id': 42,
                'nama': 'Nasi Goreng Spesial',
                'harga': 15000,
                'kategori': 'makanan',
                'tersedia': true,
                'catatan': null,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    addTearDown(api.close);

    final menu = await api.ambilMenu();

    expect(menu, hasLength(1));
    expect(menu.single.id, 42);
    expect(menu.single.nama, 'Nasi Goreng Spesial');
    expect(menu.single.tersedia, isTrue);
  });

  test('kirimPesanan menyertakan JSON dan kunci idempoten', () async {
    http.Request? permintaan;
    final api = LayananApi(
      client: MockClient((request) async {
        permintaan = request;
        return http.Response(
          jsonEncode({
            'status': 'berhasil',
            'message': 'Pesanan berhasil dibuat',
            'data': {
              'id': 3,
              'nama_pembeli': 'Budi',
              'total': 30000,
              'item': [
                {'menu_id': 42, 'porsi': 2},
              ],
            },
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(api.close);

    final hasil = await api.kirimPesanan(
      const DraftPesanan(
        namaPembeli: 'Budi',
        item: [ItemDraft(menuId: 42, porsi: 2)],
      ),
      kunciIdempoten: 'key-123',
    );

    expect(permintaan!.headers['X-Kunci-Idempoten'], 'key-123');
    expect(permintaan!.headers['Content-Type'], 'application/json');
    expect(jsonDecode(permintaan!.body), {
      'nama_pembeli': 'Budi',
      'catatan': null,
      'item': [
        {'menu_id': 42, 'porsi': 2},
      ],
    });
    expect(hasil.id, 3);
    expect(hasil.total, 30000);
  });

  test('respons validasi diterjemahkan menjadi galat per kolom', () async {
    final api = LayananApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'status': 'gagal',
            'message': 'Data tidak sah',
            'errors': {
              'nama_pembeli': ['Nama pembeli wajib diisi'],
            },
          }),
          422,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    addTearDown(api.close);

    await expectLater(
      api.kirimPesanan(
        const DraftPesanan(namaPembeli: '', item: []),
        kunciIdempoten: 'key-123',
      ),
      throwsA(
        isA<GagalValidasi>().having(
          (error) => error.kolom['nama_pembeli']!.first,
          'pesan nama',
          'Nama pembeli wajib diisi',
        ),
      ),
    );
  });
}
