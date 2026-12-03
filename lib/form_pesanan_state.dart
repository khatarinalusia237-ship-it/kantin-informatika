import 'package:flutter/material.dart';

class FormPesananState extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final catatanController = TextEditingController();
  bool _hasEdited = false;
  bool _sedangKirim = false;
  String? galatNama;
  String? galatCatatan;

  FormPesananState() {
    nameController.addListener(_handleFieldChanged);
    quantityController.addListener(_handleFieldChanged);
    catatanController.addListener(_handleFieldChanged);
  }

  bool get hasEdited => _hasEdited;
  bool get sedangKirim => _sedangKirim;
  int get quantity => int.parse(quantityController.text.trim());
  String get namaPembeli => nameController.text.trim();
  String? get catatan {
    final nilai = catatanController.text.trim();
    return nilai.isEmpty ? null : nilai;
  }

  void mulaiKirim() {
    galatNama = null;
    galatCatatan = null;
    _sedangKirim = true;
    notifyListeners();
  }

  void selesaiKirim() {
    _sedangKirim = false;
    notifyListeners();
  }

  void tampilkanGalatNama(String? pesan) {
    galatNama = pesan;
    notifyListeners();
  }

  void tampilkanGalatCatatan(String? pesan) {
    galatCatatan = pesan;
    notifyListeners();
  }

  void _handleFieldChanged() {
    if (_hasEdited ||
        (nameController.text.trim().isEmpty &&
            quantityController.text.trim().isEmpty)) {
      return;
    }

    _hasEdited = true;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController
      ..removeListener(_handleFieldChanged)
      ..dispose();
    quantityController
      ..removeListener(_handleFieldChanged)
      ..dispose();
    catatanController
      ..removeListener(_handleFieldChanged)
      ..dispose();
    super.dispose();
  }
}
