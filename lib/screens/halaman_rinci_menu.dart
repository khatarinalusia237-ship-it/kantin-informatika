import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/detail_menu_state.dart';
import 'form_pesanan.dart';
import '../state/keranjang_state.dart';
import '../models/menu.dart';

class HalamanRinciMenu extends StatelessWidget {
  const HalamanRinciMenu({super.key, required this.menu});

  final Menu menu;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DetailMenuState(),
      child: _HalamanRinciMenuView(menu: menu),
    );
  }
}

class _HalamanRinciMenuView extends StatelessWidget {
  const _HalamanRinciMenuView({required this.menu});

  final Menu menu;

  Future<void> _bukaForm(BuildContext context) async {
    final detailState = context.read<DetailMenuState>();
    if (!detailState.beginOpeningOrderForm()) return;

    try {
      final hasil = await Navigator.of(context).push<int>(
        MaterialPageRoute<int>(builder: (context) => FormPesanan(menu: menu)),
      );

      if (!context.mounted || hasil == null) return;

      final pesanGalat = context.read<KeranjangState>().tambah(
        menu,
        jumlah: hasil,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesanGalat ?? '$hasil porsi ditambahkan ke keranjang.'),
        ),
      );
    } finally {
      if (context.mounted) {
        context.read<DetailMenuState>().finishOpeningOrderForm();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(menu.nama)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Kategori: ${menu.kategori}'),
          Text('Harga: Rp${menu.harga}'),
          Text(menu.catatan ?? 'Tanpa catatan'),
          Text(menu.tersedia ? 'Tersedia' : 'Sedang habis'),
          const SizedBox(height: 16),
          Consumer<KeranjangState>(
            builder: (context, keranjang, child) {
              final jumlah = keranjang.jumlahUntuk(menu.id);
              return Text('Di keranjang: $jumlah porsi');
            },
          ),
          const SizedBox(height: 16),
          Consumer<DetailMenuState>(
            builder: (context, detailState, child) {
              return FilledButton(
                onPressed: menu.tersedia && !detailState.isOpeningOrderForm
                    ? () => _bukaForm(context)
                    : null,
                child: const Text('Tambah melalui form'),
              );
            },
          ),
        ],
      ),
    );
  }
}
