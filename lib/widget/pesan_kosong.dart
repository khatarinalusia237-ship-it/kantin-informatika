import 'package:flutter/material.dart';

class PesanKosong extends StatelessWidget {
  const PesanKosong({super.key, required this.pesan});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.restaurant_menu_outlined, size: 48),
          const SizedBox(height: 12),
          Text(pesan),
        ],
      ),
    );
  }
}
