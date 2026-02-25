import 'package:flutter/material.dart';
import 'package:online_shopping/models/product_model.dart';
import 'package:online_shopping/services/product_service.dart';

class ProductViewModel extends ChangeNotifier {
  // ViewModel state for product list, loading, errors, and pagination.
  ProductViewModel({ProductService? service})
    : _service = service ?? ProductService();

  final ProductService _service;
  final List<Product> _products = [];

  int _offset = 0;
  final int _limit = 20;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _errorMessage;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  Future<void> fetchInitialProducts() async {
    await _fetchProducts(reset: true);
  }

  Future<void> fetchMoreProducts() async {
    await _fetchProducts(reset: false);
  }

  Future<void> _fetchProducts({required bool reset}) async {
    if (reset) {
      _isLoading = true;
      _errorMessage = null;
      _offset = 0;
      _hasMore = true;
      notifyListeners();
    } else {
      if (_isLoading || _isLoadingMore || !_hasMore) return;
      _isLoadingMore = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final fetched = await _service.fetchProducts(
        offset: _offset,
        limit: _limit,
      );

      if (reset) _products.clear();
      _products.addAll(fetched);

      _offset += fetched.length;
      _hasMore = fetched.length == _limit;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
