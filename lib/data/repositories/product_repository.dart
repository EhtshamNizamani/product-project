import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zyneventures/data/models/product_model.dart';

class ProductRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collectionPath = 'products';

  Future<void> addProduct(Product product) async {
    try {
      await _db.collection(_collectionPath).add(product.toMap());
    } catch (e) {
      throw 'Failed to add product. Please try again.';
    }
  }

  /// ✅ Ab userId filter ke saath products fetch karta hai
  /// Sirf current user ke products hi return hoga
  Future<Map<String, dynamic>> getProducts({
    int limit = 10,
    DocumentSnapshot? lastDocument,
    required String userId,  // ✅ userId add kiya
  }) async {
    try {
      // ✅ createdBy field se filter karo
      Query query = _db
          .collection(_collectionPath)
          .where('createdBy', isEqualTo: userId)  // ✅ Yeh line add kiya
          .orderBy('createdBy')  // ✅ First orderBy createdBy
          .orderBy('name')
          .limit(limit);
      
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }
      
      final querySnapshot = await query.get();
      final products = querySnapshot.docs
          .map((doc) => Product.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>))
          .toList();
      final lastDoc =
          querySnapshot.docs.isNotEmpty ? querySnapshot.docs.last : null;

      return {'products': products, 'lastDocument': lastDoc};
    } catch (e) {
      print("Error fetching products: $e");
      throw 'Failed to fetch products.';
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _db
          .collection(_collectionPath)
          .doc(product.id)
          .update(product.toMap());
    } catch (e) {
      print("Error updating product: $e");
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _db.collection(_collectionPath).doc(productId).delete();
    } catch (e) {
      throw 'Failed to delete product.';
    }
  }
}