import '../models/item_keranjang.dart';

int hitungTotal(Iterable<ItemKeranjang> isi, {int ongkir = 0}) =>
    isi.fold<int>(0, (total, item) => total + item.subtotal) + ongkir;
