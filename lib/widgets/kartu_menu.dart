import 'package:flutter/material.dart';

import '../models/menu.dart';

class KartuMenuPetak extends StatelessWidget {
  const KartuMenuPetak({super.key, required this.menu, this.onTap});

  final Menu menu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return Card(
      color: warnaTema.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                menu.kategori == 'minuman'
                    ? Icons.local_cafe
                    : Icons.restaurant,
                size: 28,
                color: warnaTema.primary,
              ),
              Text(
                menu.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('Rp${menu.harga}'),
            ],
          ),
        ),
      ),
    );
  }
}
