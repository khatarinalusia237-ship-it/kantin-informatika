import 'menu.dart';

class Pesanan {
  const Pesanan({
    this.id,
    this.namaPembeli,
    this.total,
    this.menu,
    this.jumlahPorsi,
  });

  final int? id;
  final String? namaPembeli;
  final int? total;
  final Menu? menu;
  final int? jumlahPorsi;

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    final itemMentah = json['item'];
    final menuJson = json['menu'] as Map<String, dynamic>?;
    final itemPertama =
        itemMentah is List && itemMentah.isNotEmpty
        ? itemMentah.first as Map<String, dynamic>
        : null;

    return Pesanan(
      id: json['id'] as int?,
      namaPembeli: json['nama_pembeli'] as String?,
      total: json['total'] as int?,
      menu: menuJson == null ? null : Menu.fromJson(menuJson),
      jumlahPorsi: itemPertama?['porsi'] as int?,
    );
  }
}
