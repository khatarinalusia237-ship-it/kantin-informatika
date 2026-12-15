import 'package:geolocator/geolocator.dart';

class GagalLokasi implements Exception {
  const GagalLokasi(this.pesan);

  final String pesan;
}

Future<Position> ambilPosisi() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const GagalLokasi('Lokasi HP mati. Nyalakan dulu.');
  }

  var izin = await Geolocator.checkPermission();
  if (izin == LocationPermission.denied) {
    izin = await Geolocator.requestPermission();
  }
  if (izin == LocationPermission.denied) {
    throw const GagalLokasi('Izin lokasi ditolak.');
  }
  if (izin == LocationPermission.deniedForever) {
    throw const GagalLokasi('Izin ditolak permanen. Buka Pengaturan.');
  }
  if (izin == LocationPermission.unableToDetermine) {
    throw const GagalLokasi('Status izin lokasi tidak dapat ditentukan.');
  }

  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );
}

const double latKantin = -7.99530;
const double lngKantin = 112.61790;
const double batasAntarMeter = 1000;

String cekJangkauan(Position posisi) {
  final jarak = Geolocator.distanceBetween(
    posisi.latitude,
    posisi.longitude,
    latKantin,
    lngKantin,
  );
  if (jarak > batasAntarMeter) {
    return 'Di luar jangkauan antar (${(jarak / 1000).toStringAsFixed(1)} km).';
  }
  return 'Anda ${jarak.round()} m dari kantin. Bisa diantar.';
}
