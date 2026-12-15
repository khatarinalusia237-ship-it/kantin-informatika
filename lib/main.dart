import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/halaman_menu.dart'
    show warnaHitam, warnaPanel, warnaPink, warnaPinkMuda;
import 'screens/halaman_tentang.dart';
import 'screens/halaman_utama.dart';
import 'screens/halaman_foto_menu.dart';
import 'screens/halaman_lokasi.dart';
import 'lokal/sumber_lokal.dart';
import 'lokal/sumber_lokal_pesanan.dart';
import 'repositori/repo_menu_api.dart';
import 'repositori/repositori_pesanan.dart';
import 'repositori/repositori_pesanan_api.dart';
import 'state/keranjang_state.dart';
import 'navigation/jalur.dart';
import 'services/api_service.dart';
import 'state/menu_state.dart';
import 'state/navigasi_state.dart';
import 'state/riwayat_pesanan_state.dart';

export 'screens/halaman_menu.dart'
    show
        KartuMenu,
        formatRupiah,
        warnaHitam,
        warnaPanel,
        warnaPink,
        warnaPinkMuda;

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KeranjangState()),
        Provider<LayananApi>(
          create: (_) => LayananApi(),
          dispose: (_, layananApi) => layananApi.close(),
        ),
        Provider<SumberLokalPesanan>(create: (_) => SumberLokalPesanan()),
        Provider<RepositoriPesanan>(
          create: (context) => RepositoriPesananApi(
            layanan: context.read<LayananApi>(),
            lokal: context.read<SumberLokalPesanan>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RiwayatPesananState(lokal: context.read<SumberLokalPesanan>())
                ..muat(),
        ),
        ChangeNotifierProvider(
          create: (context) => MenuState(
            muatSaatDibuat: true,
            layananApi: context.read<LayananApi>(),
            repositori: RepositoriMenuApi(
              layanan: context.read<LayananApi>(),
              lokal: SumberLokalMenu(),
            ),
          ),
        ),
        ChangeNotifierProvider(create: (_) => NavigasiState()),
      ],
      child: const AplikasiKantin(),
    ),
  );
}

class AplikasiKantin extends StatelessWidget {
  const AplikasiKantin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kantin Informatika',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: warnaPink,
              brightness: Brightness.dark,
            ).copyWith(
              primary: warnaPink,
              onPrimary: warnaHitam,
              secondary: warnaPinkMuda,
              onSecondary: warnaHitam,
              surface: warnaPanel,
              onSurface: Colors.white,
            ),
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: warnaHitam,
          foregroundColor: warnaPink,
        ),
        dividerColor: warnaPink,
      ),
      initialRoute: Jalur.utama,
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/wallpaper_kantin.jpg',
                fit: BoxFit.cover,
              ),
            ),
            const Positioned.fill(
              child: ColoredBox(color: Color.fromRGBO(8, 6, 10, 0.48)),
            ),
            ?child,
          ],
        );
      },
      routes: {
        Jalur.utama: (context) => const HalamanUtama(),
        Jalur.tentang: (context) => const HalamanTentang(),
        Jalur.fotoMenu: (context) => const HalamanFotoMenu(),
        Jalur.lokasi: (context) => const HalamanLokasi(),
      },
    );
  }
}
