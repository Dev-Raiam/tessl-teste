import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/catalog_offer.dart';
import '../../domain/entities/offer_filter.dart';
import '../../domain/usecases/catalog_usecases.dart';

/// Busca, filtros e resultado do catálogo.
class CatalogController extends ChangeNotifier {
  CatalogController(this._search, {OfferFilter initial = const OfferFilter()}) : _filter = initial;

  final SearchOffers _search;
  OfferFilter _filter;
  List<CatalogOffer> results = const [];
  String? error;
  bool loading = false;
  Timer? _debounce;
  int _request = 0;

  OfferFilter get filter => _filter;

  Future<void> load() async {
    final request = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    final result = await _search(_filter);
    if (request != _request) return;
    result.fold((items) => results = items, (failure) => error = failure.message);
    loading = false;
    notifyListeners();
  }

  /// Atualiza a busca por texto com um pequeno atraso enquanto o usuário digita.
  void setQuery(String query) {
    _debounce?.cancel();
    _filter = _filter.copyWith(query: query);
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  void setSort(OfferSort sort) {
    _filter = _filter.copyWith(sort: sort);
    load();
  }

  void applyFilter(OfferFilter filter) {
    _filter = filter;
    load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _request++;
    super.dispose();
  }
}
