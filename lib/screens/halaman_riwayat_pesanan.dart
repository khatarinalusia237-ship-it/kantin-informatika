import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/riwayat_pesanan_state.dart';

class HalamanRiwayatPesanan extends StatelessWidget {
  const HalamanRiwayatPesanan({super.key});

  @override
  Widget build(BuildContext context) {
    final riwayat = context.watch<RiwayatPesananState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat pesanan')),
      body: RefreshIndicator(
        onRefresh: riwayat.muat,
        child: riwayat.sedangMemuat && riwayat.pesananMenunggu.isEmpty
            ? ListView(
                physics: AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 240,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : riwayat.pesanGalat != null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 240,
                    child: Center(child: Text(riwayat.pesanGalat!)),
                  ),
                ],
              )
            : riwayat.pesananMenunggu.isEmpty
            ? ListView(
                physics: AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 240,
                    child: Center(child: Text('Belum ada pesanan tertunda')),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: riwayat.pesananMenunggu.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = riwayat.pesananMenunggu[index];
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.sync, color: Colors.amber.shade300),
                      title: Text(item.ringkasan),
                      subtitle: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Menunggu terkirim',
                            style: TextStyle(color: Colors.amber),
                          ),
                          Text(
                            'Nomor pesanan diberikan server setelah pesanan diterima.',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
