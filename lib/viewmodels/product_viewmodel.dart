import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:zyneventures/core/services/firebase_storage_service.dart';
import 'package:zyneventures/data/models/product_model.dart';
import 'package:zyneventures/data/repositories/auth_repository.dart';
import 'package:zyneventures/data/repositories/product_repository.dart';
import 'package:zyneventures/locator.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _productRepository;
  ProductViewModel({required ProductRepository productRepository})
      : _productRepository = productRepository;
  final FirebaseStorageService _storageService = FirebaseStorageService();

  // --- STATE VARIABLES ---
  List<Product> products = [];
  bool _isInitialLoading = false;
  bool _isFetchingMore = false;
  bool _hasMoreProducts = true;
  DocumentSnapshot? _lastDocument;

  bool _isAddingProduct = false;
  bool _isUpdatingProduct = false;
  bool _isDeletingProduct = false;

  // --- PUBLIC GETTERS ---
  bool get isInitialLoading => _isInitialLoading;
  bool get isFetchingMore => _isFetchingMore;
  bool get hasMoreProducts => _hasMoreProducts;
  bool get isAddingProduct => _isAddingProduct;
  bool get isUpdatingProduct => _isUpdatingProduct;
  bool get isDeletingProduct => _isDeletingProduct;

  // ✅ Helper: Current user ka ID get karo
  String _getCurrentUserId() {
    final user = locator<AuthRepository>().currentUser;
    if (user == null) throw Exception("User not logged in");
    return user.uid;
  }

  // --- PRODUCT FETCHING LOGIC ---

  /// ✅ userId ke saath initial products fetch karo
  Future<void> fetchInitialProducts() async {
    if (_isInitialLoading) return;

    _isInitialLoading = true;
    notifyListeners();

    try {
      final userId = _getCurrentUserId();  // ✅ Current user ka ID
      final result = await _productRepository.getProducts(
        limit: 10,
        userId: userId,  // ✅ Pass userId
      );
      products = result['products'];
      _lastDocument = result['lastDocument'];
      _hasMoreProducts = products.length == 10;
    } catch (e) {
      rethrow;
    } finally {
      _isInitialLoading = false;
      notifyListeners();
    }
  }

  /// ✅ userId ke saath more products fetch karo
  Future<void> fetchMoreProducts() async {
    if (_isFetchingMore || !_hasMoreProducts) return;

    _isFetchingMore = true;
    notifyListeners();

    try {
      final userId = _getCurrentUserId();  // ✅ Current user ka ID
      final result = await _productRepository.getProducts(
        limit: 10,
        lastDocument: _lastDocument,
        userId: userId,  // ✅ Pass userId
      );
      final List<Product> newProducts = result['products'];

      if (newProducts.isNotEmpty) {
        _lastDocument = result['lastDocument'];
        products.addAll(newProducts);
        if (newProducts.length < 10) {
          _hasMoreProducts = false;
        }
      } else {
        _hasMoreProducts = false;
      }
    } catch (e) {
      rethrow;
    } finally {
      _isFetchingMore = false;
      notifyListeners();
    }
  }

  // --- PRODUCT CRUD OPERATIONS ---

  Future<void> addProduct(Product newProduct, {File? imageFile}) async {
    _isAddingProduct = true;
    notifyListeners();

    try {
      String? imageUrl;

      if (imageFile != null) {
        final tempId = DateTime.now().millisecondsSinceEpoch.toString();
        imageUrl = await _storageService.uploadProductImage(
          imageFile: imageFile,
          productId: tempId,
        );
      }

      final productWithImage = Product(
        name: newProduct.name,
        description: newProduct.description,
        price: newProduct.price,
        createdBy: newProduct.createdBy,
        imageUrl: imageUrl,
      );

      await _productRepository.addProduct(productWithImage);
      await refreshProducts();
    } catch (e) {
      rethrow;
    } finally {
      _isAddingProduct = false;
      notifyListeners();
    }
  }

  Future<Product> updateProduct(
    Product updatedProduct, {
    File? newImageFile,
  }) async {
    _isUpdatingProduct = true;
    notifyListeners();

    final int productIndex = products.indexWhere(
      (p) => p.id == updatedProduct.id,
    );
    if (productIndex == -1) {
      _isUpdatingProduct = false;
      notifyListeners();
      throw Exception("Product not found in the list.");
    }

    final Product oldProduct = products[productIndex];

    try {
      String? imageUrl = updatedProduct.imageUrl;

      if (newImageFile != null) {
        if (oldProduct.imageUrl != null && oldProduct.imageUrl!.isNotEmpty) {
          await _storageService.deleteProductImage(oldProduct.imageUrl!);
        }

        imageUrl = await _storageService.uploadProductImage(
          imageFile: newImageFile,
          productId: updatedProduct.id!,
        );
      }

      final productWithImage = Product(
        id: updatedProduct.id,
        name: updatedProduct.name,
        description: updatedProduct.description,
        price: updatedProduct.price,
        createdBy: updatedProduct.createdBy,
        imageUrl: imageUrl,
      );

      products[productIndex] = productWithImage;
      notifyListeners();

      await _productRepository.updateProduct(productWithImage);

      return productWithImage;
    } catch (e) {
      products[productIndex] = oldProduct;
      notifyListeners();
      rethrow;
    } finally {
      _isUpdatingProduct = false;
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      final product = products.firstWhere((p) => p.id == productId);

      if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
        await _storageService.deleteProductImage(product.imageUrl!);
      }

      await _productRepository.deleteProduct(productId);
      products.removeWhere((p) => p.id == productId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> refreshProducts() async {
    _lastDocument = null;
    _hasMoreProducts = true;
    products.clear();

    await fetchInitialProducts();
  }
}