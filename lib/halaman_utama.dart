import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_keranjang.dart';
import 'halaman_menu.dart';
import 'jalur.dart';
import 'lencana_keranjang.dart';
import 'navigasi_state.dart';

class HalamanUtama extends StatelessWidget {
  const HalamanUtama({super.key});

  @override
  Widget build(BuildContext context) {
    final navigasi = context.watch<NavigasiState>();
    const isiTab = [
      HalamanMenu(),
      HalamanKeranjang(),
      Center(child: Text('Halaman akun')),
    ];

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('Kantin Khatarina Lusia')),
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
          NavigationDestination(
            icon: LencanaKeranjang(),
            label: 'Keranjang',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}
