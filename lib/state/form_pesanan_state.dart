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
    nameController.addListener(_handleNameChanged);
    quantityController.addListener(_handleQuantityChanged);
    catatanController.addListener(_handleCatatanChanged);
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

  void _handleNameChanged() {
    final wasEdited = _hasEdited;
    final hadError = galatNama != null;
    _hasEdited = true;
    galatNama = null;
    if (!wasEdited || hadError) notifyListeners();
  }

  void _handleQuantityChanged() {
    if (_hasEdited) return;
    _hasEdited = true;
    notifyListeners();
  }

  void _handleCatatanChanged() {
    final wasEdited = _hasEdited;
    final hadError = galatCatatan != null;
    _hasEdited = true;
    galatCatatan = null;
    if (!wasEdited || hadError) notifyListeners();
  }

  @override
  void dispose() {
    nameController
      ..removeListener(_handleNameChanged)
      ..dispose();
    quantityController
      ..removeListener(_handleQuantityChanged)
      ..dispose();
    catatanController
      ..removeListener(_handleCatatanChanged)
      ..dispose();
    super.dispose();
  }
}
