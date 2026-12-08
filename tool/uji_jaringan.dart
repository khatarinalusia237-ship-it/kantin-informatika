import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:kantin_informatika/config/konfigurasi.dart';

Future<void> main() async {
  final alamat = Uri.parse('$alamatDasar/api/menu');
  final tanggapan = await http.get(alamat);

  stdout.writeln('GET $alamat');
  stdout.writeln('STATUS: ${tanggapan.statusCode}');
  stdout.writeln('HASIL:');
  stdout.writeln(tanggapan.body);
}
