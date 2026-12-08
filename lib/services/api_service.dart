import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/draft_pesanan.dart';
import 'galat_api.dart';
import '../config/konfigurasi.dart';
import '../models/menu.dart';
import 'pengecualian_jaringan.dart';
import '../models/pesanan.dart';

class LayananApi {
  LayananApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  void close() {
    _client.close();
  }

  Future<List<Menu>> ambilMenu() async {
    final tanggapan = await _kirim(
      () => _client.get(
        Uri.parse('$alamatDasar/api/menu'),
        headers: const {'Accept': 'application/json'},
      ),
    );

    if (tanggapan.statusCode != 200) {
      _lemparGalat(tanggapan);
    }

    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    final data = tubuh['data'] as List<dynamic>;
    return data.map((e) => Menu.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Pesanan> kirimPesanan(
    DraftPesanan draft, {
    required String kunciIdempoten,
  }) async {
    final tanggapan = await _kirim(
      () => _client.post(
        Uri.parse('$alamatDasar/api/pesanan'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-Kunci-Idempoten': kunciIdempoten,
        },
        body: jsonEncode(draft.toJson()),
      ),
    );

    if (tanggapan.statusCode == 200 || tanggapan.statusCode == 201) {
      final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
      return Pesanan.fromJson(tubuh['data'] as Map<String, dynamic>);
    }

    _lemparGalat(tanggapan);
  }

  Future<http.Response> _kirim(Future<http.Response> Function() aksi) async {
    try {
      return await aksi().timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw GagalJaringan('Server tidak menjawab dalam 10 detik');
    } on http.ClientException {
      throw GagalJaringan('Sambungan terputus');
    } catch (error) {
      if (adalahSocketException(error)) {
        throw GagalJaringan('Tidak ada sambungan ke server');
      }
      rethrow;
    }
  }

  Never _lemparGalat(http.Response tanggapan) {
    Map<String, dynamic> tubuh;
    try {
      tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    } catch (_) {
      throw GagalServer(tanggapan.statusCode, 'Tanggapan server tidak terbaca');
    }

    final pesan = tubuh['message'] as String? ?? 'Galat di server';

    switch (tanggapan.statusCode) {
      case 422:
        final mentah =
            (tubuh['errors'] as Map<String, dynamic>?) ??
            const <String, dynamic>{};
        throw GagalValidasi(
          mentah.map(
            (kolom, daftar) => MapEntry(
              kolom,
              (daftar as List).map((e) => e.toString()).toList(),
            ),
          ),
        );
      case 409:
        throw GagalKonflik(pesan);
      default:
        throw GagalServer(tanggapan.statusCode, pesan);
    }
  }
}
