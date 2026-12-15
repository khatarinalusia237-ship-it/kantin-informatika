import 'package:flutter/material.dart';

import '../services/layanan_lokasi.dart';

class HalamanLokasi extends StatefulWidget {
  const HalamanLokasi({super.key});

  @override
  State<HalamanLokasi> createState() => _HalamanLokasiState();
}

class _HalamanLokasiState extends State<HalamanLokasi> {
  String _info = 'Tekan tombol untuk mengecek lokasi';
  bool _memuat = false;

  Future<void> _cek() async {
    setState(() => _memuat = true);
    try {
      final posisi = await ambilPosisi();
      if (!mounted) return;
      setState(() {
        _info =
            'Lat ${posisi.latitude.toStringAsFixed(5)}\n'
            'Lng ${posisi.longitude.toStringAsFixed(5)}\n'
            'Akurasi ${posisi.accuracy.round()} m\n'
            '${cekJangkauan(posisi)}';
      });
    } on GagalLokasi catch (galat) {
      if (!mounted) return;
      setState(() => _info = galat.pesan);
    } on Exception catch (galat) {
      if (!mounted) return;
      setState(() => _info = 'Gagal mendapatkan lokasi: $galat');
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Lokasi')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_info, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _memuat ? null : _cek,
                child: Text(_memuat ? 'Mencari...' : 'Cek lokasi saya'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
