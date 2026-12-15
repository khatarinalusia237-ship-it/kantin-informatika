import 'package:flutter/widgets.dart';

import '../services/galat_api.dart';
import '../services/api_service.dart';
import '../models/menu.dart';
import '../repositori/repo_menu.dart';

enum KeadaanMuatMenu { awal, memuat, berhasil, gagal }

class MenuState extends ChangeNotifier {
  MenuState({
    this.muatSaatDibuat = false,
    LayananApi? layananApi,
    this.repositori,
  }) : _ownsLayananApi = layananApi == null,
       _layananApi = layananApi ?? LayananApi() {
    searchController.addListener(_handleSearchChanged);
    if (muatSaatDibuat) {
      muatDariServer();
    }
  }

  final bool muatSaatDibuat;
  final bool _ownsLayananApi;
  final LayananApi _layananApi;
  final RepositoriMenu? repositori;
  List<Menu> _menus = const [];
  KeadaanMuatMenu _keadaan = KeadaanMuatMenu.awal;
  String? _pesanGalat;
  bool _dariCache = false;
  DateTime? _diperbaruiPada;
  bool _sedangMuat = false;
  final TextEditingController searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = 'semua';

  List<Menu> get menus => _menus;
  KeadaanMuatMenu get keadaan => _keadaan;
  String? get pesanGalat => _pesanGalat;
  String get selectedCategory => _selectedCategory;
  bool get sedangMuat => _sedangMuat;
  bool get dariCache => _dariCache;
  DateTime? get diperbaruiPada => _diperbaruiPada;

  List<Menu> get filteredMenus {
    final normalizedQuery = _query.toLowerCase().trim();
    var result = normalizedQuery.isEmpty
        ? _menus
        : _menus
              .where(
                (menu) =>
                    menu.nama.toLowerCase().contains(normalizedQuery) ||
                    menu.kategori.toLowerCase().contains(normalizedQuery),
              )
              .toList();

    if (_selectedCategory != 'semua') {
      result = result
          .where((menu) => menu.kategori == _selectedCategory)
          .toList();
    }

    return result;
  }

  List<Menu> get availableMenus =>
      _menus.where((menu) => menu.tersedia).toList();

  int get availableMenuTotal =>
      availableMenus.fold(0, (total, menu) => total + menu.harga);

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
  }

  Future<void> muatDariServer() async {
    if (_sedangMuat) return;

    _sedangMuat = true;
    _pesanGalat = null;
    _dariCache = false;
    _diperbaruiPada = null;
    _keadaan = KeadaanMuatMenu.memuat;
    notifyListeners();

    try {
      final sumber = repositori;
      if (sumber != null) {
        await for (final hasil in sumber.pantauMenu()) {
          _menus = List.unmodifiable(hasil.daftar);
          _dariCache = hasil.dariCache;
          _diperbaruiPada = hasil.diperbaruiPada;
          _keadaan = KeadaanMuatMenu.berhasil;
          notifyListeners();
        }
      } else {
        final hasil = await _layananApi.ambilMenu();
        _menus = List.unmodifiable(hasil);
      }
      _keadaan = KeadaanMuatMenu.berhasil;
    } on GagalJaringan catch (e) {
      _pesanGalat = e.pesan;
      _keadaan = KeadaanMuatMenu.gagal;
    } on GagalKonflik catch (e) {
      _pesanGalat = e.pesan;
      _keadaan = KeadaanMuatMenu.gagal;
    } on GagalServer catch (e) {
      _pesanGalat = 'Ada gangguan di server kami (${e.kode})';
      _keadaan = KeadaanMuatMenu.gagal;
    } finally {
      _sedangMuat = false;
      notifyListeners();
    }
  }

  void _handleSearchChanged() {
    _query = searchController.text;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController
      ..removeListener(_handleSearchChanged)
      ..dispose();
    if (_ownsLayananApi) _layananApi.close();
    super.dispose();
  }
}
