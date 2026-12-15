import 'package:flutter/services.dart';

const String _alamatServerOverride = String.fromEnvironment('API_BASE_URL');

final String alamatDasar = _alamatServerOverride.isNotEmpty
    ? _alamatServerOverride
    : switch (appFlavor) {
        'dev' => 'http://10.0.2.2:8000',
        _ => 'https://lkm-kantin-backend.shinboyman28.workers.dev',
      };
