import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/keranjang_state.dart';

class HalamanKeranjang extends StatelessWidget {
  const HalamanKeranjang({super.key});

  @override
  Widget build(BuildContext context) {
    final keranjang = context.watch<KeranjangState>();
    final items = keranjang.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan keranjang',
            onPressed: items.isEmpty
                ? null
                : () => context.read<KeranjangState>().kosongkan(),
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = items[index];
                return Column(
                  key: ValueKey(item.menu.id),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.menu.nama,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text('${item.jumlah} porsi × Rp${item.menu.harga}'),
                    Text('Subtotal: Rp${item.subtotal}'),
                    Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          tooltip: 'Kurangi ${item.menu.nama}',
                          onPressed: () => context
                              .read<KeranjangState>()
                              .kurangi(item.menu.id),
                          icon: const Icon(Icons.remove),
                        ),
                        IconButton(
                          tooltip: 'Tambah ${item.menu.nama}',
                          onPressed: () {
                            final galat = context.read<KeranjangState>().tambah(
                              item.menu,
                            );
                            if (galat != null) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(galat)));
                            }
                          },
                          icon: const Icon(Icons.add),
                        ),
                        TextButton(
                          onPressed: () => context.read<KeranjangState>().hapus(
                            item.menu.id,
                          ),
                          child: const Text('Hapus menu'),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${keranjang.jumlahJenis} jenis • '
            '${keranjang.totalPorsi} porsi\n'
            'Total: Rp${keranjang.totalHarga}',
          ),
        ),
      ),
    );
  }
}
