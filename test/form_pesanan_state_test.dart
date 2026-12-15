import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/state/form_pesanan_state.dart';

void main() {
  test('catatan saja menandai form berubah', () {
    final state = FormPesananState();
    addTearDown(state.dispose);

    state.catatanController.text = 'Tanpa bawang';

    expect(state.hasEdited, isTrue);
  });

  test('mengubah kolom menghapus galat server untuk kolom itu', () {
    final state = FormPesananState();
    addTearDown(state.dispose);

    state.tampilkanGalatNama('Nama ditolak');
    state.tampilkanGalatCatatan('Catatan ditolak');
    state.nameController.text = 'Andi';

    expect(state.galatNama, isNull);
    expect(state.galatCatatan, 'Catatan ditolak');

    state.catatanController.text = 'Tidak pedas';

    expect(state.galatCatatan, isNull);
  });
}
