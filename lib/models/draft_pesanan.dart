class DraftPesanan {
  const DraftPesanan({
    required this.namaPembeli,
    required this.item,
    this.catatan,
  });

  final String namaPembeli;
  final String? catatan;
  final List<ItemDraft> item;

  factory DraftPesanan.fromJson(Map<String, dynamic> json) => DraftPesanan(
    namaPembeli: json['nama_pembeli'] as String,
    catatan: json['catatan'] as String?,
    item: (json['item'] as List<dynamic>)
        .map((nilai) => ItemDraft.fromJson(nilai as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'nama_pembeli': namaPembeli,
    'catatan': catatan,
    'item': item.map((e) => e.toJson()).toList(),
  };
}

class ItemDraft {
  const ItemDraft({required this.menuId, required this.porsi});

  final int menuId;
  final int porsi;

  factory ItemDraft.fromJson(Map<String, dynamic> json) =>
      ItemDraft(menuId: json['menu_id'] as int, porsi: json['porsi'] as int);

  Map<String, dynamic> toJson() => {'menu_id': menuId, 'porsi': porsi};
}
