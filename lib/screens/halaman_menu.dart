import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_rinci_menu.dart';
import '../navigation/jalur.dart';
import '../models/menu.dart';
import '../state/menu_state.dart';
import '../state/pemilih_porsi_state.dart';
import '../widgets/kartu_galat.dart';
import '../widgets/pesan_kosong.dart';

const warnaHitam = Color(0xFF08060A);
const warnaPanel = Color(0xFF171219);
const warnaPink = Color(0xFFFF1493);
const warnaPinkMuda = Color(0xFFFF8AC4);

String formatRupiah(int nilai) {
  final angka = nilai.toString();
  final hasil = StringBuffer();

  for (var index = 0; index < angka.length; index++) {
    final sisa = angka.length - index;
    hasil.write(angka[index]);
    if (sisa > 1 && sisa % 3 == 1) {
      hasil.write('.');
    }
  }

  return 'Rp${hasil.toString()}';
}

class HalamanMenu extends StatelessWidget {
  const HalamanMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final menuState = context.watch<MenuState>();
    final hasil = menuState.filteredMenus;
    final menuTersedia = menuState.availableMenus;
    final totalHarga = menuState.availableMenuTotal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Kantin'),
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Buka laci navigasi',
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).pushNamed(Jalur.tentang);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: menuState.searchController,
              decoration: InputDecoration(
                hintText: 'Cari menu',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: menuState.searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Bersihkan pencarian',
                        onPressed: menuState.clearSearch,
                        icon: const Icon(Icons.clear),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final kategori in const ['semua', 'makanan', 'minuman'])
                  ChoiceChip(
                    label: Text(
                      kategori[0].toUpperCase() + kategori.substring(1),
                    ),
                    selected: menuState.selectedCategory == kategori,
                    onSelected: (_) => menuState.selectCategory(kategori),
                  ),
              ],
            ),
          ),
          if (menuState.dariCache)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                'Menampilkan data tersimpan per ${_format(menuState.diperbaruiPada)}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          Expanded(
            child: switch (menuState.keadaan) {
              KeadaanMuatMenu.awal || KeadaanMuatMenu.memuat => const Center(
                child: CircularProgressIndicator(),
              ),
              KeadaanMuatMenu.gagal => KartuGalat(
                pesan: menuState.pesanGalat ?? 'Gagal memuat menu',
                onCobaLagi: menuState.muatDariServer,
              ),
              KeadaanMuatMenu.berhasil =>
                menuState.menus.isEmpty
                    ? const PesanKosong(pesan: 'Belum ada menu hari ini')
                    : hasil.isEmpty
                    ? const Center(child: Text('Menu tidak ditemukan'))
                    : ListView.builder(
                        itemCount: hasil.length,
                        itemBuilder: (context, indeks) {
                          return KartuMenu(
                            menu: hasil[indeks],
                            onTap: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (context) =>
                                      HalamanRinciMenu(menu: hasil[indeks]),
                                ),
                              );
                            },
                          );
                        },
                      ),
            },
          ),
          const PemilihPorsi(),
          Container(
            decoration: BoxDecoration(
              color: warnaPanel,
              border: Border(top: BorderSide(color: warnaPink.withAlpha(160))),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${menuTersedia.length} menu tersedia'),
                    ),
                    Text('Total ${formatRupiah(totalHarga)}'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _format(DateTime? waktu) {
  if (waktu == null) return '-';
  final jam = waktu.hour.toString().padLeft(2, '0');
  final menit = waktu.minute.toString().padLeft(2, '0');
  return 'pukul $jam.$menit';
}

class KartuMenu extends StatelessWidget {
  const KartuMenu({super.key, required this.menu, this.onTap});

  final Menu menu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: warnaPanel.withAlpha(220),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: warnaPink.withAlpha(100)),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final ringkas = constraints.maxWidth < 360;
              final detailMenu = Column(
                key: ValueKey(ringkas ? 'detail-ringkas' : 'detail-lebar'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  LabelKategori(
                    kategori: menu.kategori,
                    tersedia: menu.tersedia,
                  ),
                  if (ringkas) ...[
                    const SizedBox(height: 4),
                    Text(formatRupiah(menu.harga)),
                  ],
                ],
              );

              return Row(
                children: [
                  Icon(
                    menu.kategori == 'minuman'
                        ? Icons.local_cafe
                        : Icons.restaurant,
                    size: 36,
                    color: warnaPink,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: detailMenu),
                  if (!ringkas) ...[
                    const SizedBox(width: 12),
                    Text(formatRupiah(menu.harga)),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class LabelKategori extends StatelessWidget {
  const LabelKategori({
    super.key,
    required this.kategori,
    required this.tersedia,
  });

  final String kategori;
  final bool tersedia;

  @override
  Widget build(BuildContext context) {
    final warnaMakanan = kategori == 'makanan';
    final warnaLatar = !tersedia
        ? const Color(0xFF302A31)
        : warnaMakanan
        ? const Color(0xFF48102F)
        : const Color(0xFF291422);
    final warnaTeks = !tersedia
        ? Colors.white70
        : warnaMakanan
        ? warnaPink
        : warnaPinkMuda;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warnaTeks.withAlpha(150)),
      ),
      child: Text(
        tersedia ? kategori : 'habis',
        style: TextStyle(
          color: warnaTeks,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class PemilihPorsi extends StatelessWidget {
  const PemilihPorsi({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => PemilihPorsiState(),
    child: const _PemilihPorsiView(),
  );
}

class _PemilihPorsiView extends StatelessWidget {
  const _PemilihPorsiView();

  @override
  Widget build(BuildContext context) {
    final porsi = context.watch<PemilihPorsiState>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Porsi: ${porsi.quantity}'),
        IconButton(
          tooltip: 'Tambah porsi',
          onPressed: porsi.increment,
          color: warnaPink,
          icon: const Icon(Icons.add),
        ),
        IconButton(
          tooltip: 'Kurangi porsi',
          onPressed: porsi.decrement,
          color: warnaPink,
          icon: const Icon(Icons.remove),
        ),
      ],
    );
  }
}
