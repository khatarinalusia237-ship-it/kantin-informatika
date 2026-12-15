import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_keranjang.dart';
import 'halaman_menu.dart';
import 'halaman_riwayat_pesanan.dart';
import '../navigation/jalur.dart';
import '../widgets/lencana_keranjang.dart';
import '../state/navigasi_state.dart';

class HalamanUtama extends StatelessWidget {
  const HalamanUtama({super.key});

  @override
  Widget build(BuildContext context) {
    final navigasi = context.watch<NavigasiState>();
    const isiTab = [
      HalamanMenu(),
      HalamanKeranjang(),
      HalamanRiwayatPesanan(),
      Center(child: Text('Halaman akun')),
    ];

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('Kantin Khatarina Lusia')),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil foto menu'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(Jalur.fotoMenu);
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Cek lokasi dan jangkauan antar'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(Jalur.lokasi);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang aplikasi khatarina ;D '),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(Jalur.tentang);
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(index: navigasi.selectedTab, children: isiTab),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigasi.selectedTab,
        onDestinationSelected: navigasi.selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(icon: LencanaKeranjang(), label: 'Keranjang'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}
