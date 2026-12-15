import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/draft_pesanan.dart';
import '../state/form_pesanan_state.dart';
import '../services/galat_api.dart';
import '../models/menu.dart';
import '../repositori/repositori_pesanan.dart';
import '../state/riwayat_pesanan_state.dart';

class FormPesanan extends StatelessWidget {
  const FormPesanan({super.key, required this.menu});

  final Menu menu;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FormPesananState(),
      child: _FormPesananView(menu: menu),
    );
  }
}

class _FormPesananView extends StatelessWidget {
  const _FormPesananView({required this.menu});

  final Menu menu;

  Future<bool> _tanyaKeluar(BuildContext context) async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Lu yakin mo Keluar tanpa yimpan?'),
          content: const Text('Isian yang lu pesan bakal hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    return jawaban ?? false;
  }

  Future<void> _simpan(BuildContext context) async {
    final formState = context.read<FormPesananState>();
    if (formState.sedangKirim) return;
    if (!formState.formKey.currentState!.validate()) return;

    formState.formKey.currentState!.save();
    formState.mulaiKirim();

    final draft = DraftPesanan(
      namaPembeli: formState.namaPembeli,
      catatan: formState.catatan,
      item: [ItemDraft(menuId: menu.id, porsi: formState.quantity)],
    );

    try {
      final hasil = await context.read<RepositoriPesanan>().buatPesanan(draft);
      if (!context.mounted) return;

      if (hasil.diantrekan) {
        await context.read<RiwayatPesananState>().muat();
        if (!context.mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Pesanan menunggu terkirim. Lihat tab Riwayat.'),
          ),
        );
        return;
      }

      Navigator.of(context).pop<int>(formState.quantity);
    } on GagalValidasi catch (e) {
      if (!context.mounted) return;
      formState.tampilkanGalatNama(e.kolom['nama_pembeli']?.first);
      formState.tampilkanGalatCatatan(e.kolom['catatan']?.first);
    } on GagalApi catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.pesan)));
    } finally {
      if (context.mounted) formState.selesaiKirim();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FormPesananState>(
      builder: (context, formState, child) {
        return PopScope<int>(
          canPop: !formState.hasEdited,
          onPopInvokedWithResult: (sudahTutup, hasil) async {
            if (sudahTutup) return;

            final jadiKeluar = await _tanyaKeluar(context);
            if (jadiKeluar && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
            appBar: AppBar(title: Text('Pesan ${menu.nama}')),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formState.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      key: const ValueKey('nama-pemesan'),
                      controller: formState.nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama pembeli',
                        border: const OutlineInputBorder(),
                        errorText: formState.galatNama,
                      ),
                      validator: (nilai) {
                        if (nilai == null || nilai.trim().isEmpty) {
                          return 'Nama wajib diisi';
                        }
                        if (nilai.trim().length < 3) {
                          return 'Nama minimal 3 huruf';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('jumlah-porsi'),
                      controller: formState.quantityController,
                      decoration: InputDecoration(
                        labelText: 'Jumlah porsi',
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (nilai) {
                        if (nilai == null || nilai.trim().isEmpty) {
                          return 'Jumlah porsi wajib lu isi';
                        }

                        final angka = int.tryParse(nilai.trim());
                        if (angka == null) {
                          return 'Isi dengan angka saja';
                        }
                        if (angka < 1 || angka > 10) {
                          return 'Pesanan 1 sampai 10 porsi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: formState.catatanController,
                      decoration: InputDecoration(
                        labelText: 'Catatan',
                        border: const OutlineInputBorder(),
                        errorText: formState.galatCatatan,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: formState.sedangKirim
                          ? null
                          : () => _simpan(context),
                      child: Text(
                        formState.sedangKirim ? 'Mengirim...' : 'Kirim pesanan',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
