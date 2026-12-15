import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class HalamanFotoMenu extends StatefulWidget {
  const HalamanFotoMenu({super.key});

  @override
  State<HalamanFotoMenu> createState() => _HalamanFotoMenuState();
}

class _HalamanFotoMenuState extends State<HalamanFotoMenu> {
  final _pemilih = ImagePicker();
  XFile? _foto;
  int? _ukuranKb;
  bool _memuat = false;

  Future<void> _ambilFoto(ImageSource sumber) async {
    setState(() => _memuat = true);
    try {
      final foto = await _pemilih.pickImage(
        source: sumber,
        maxWidth: 1024,
        imageQuality: 70,
      );
      if (foto == null) return;

      final ukuran = await foto.length();
      if (!mounted) return;
      setState(() {
        _foto = foto;
        _ukuranKb = ukuran ~/ 1024;
      });
    } on PlatformException catch (galat) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: ${galat.message}')),
      );
    } on FileSystemException catch (galat) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membaca foto: ${galat.message}')),
      );
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto Menu')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: _memuat
                  ? const Center(child: CircularProgressIndicator())
                  : _foto == null
                  ? const Center(child: Text('Belum ada foto'))
                  : Image.file(File(_foto!.path), fit: BoxFit.contain),
            ),
            if (_ukuranKb != null) Text('Ukuran: $_ukuranKb KB'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _memuat
                        ? null
                        : () => _ambilFoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _memuat
                        ? null
                        : () => _ambilFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
