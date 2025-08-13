// product_service.dart

import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../models/product.dart' as model;

class ProductService {
  final firestore.FirebaseFirestore _firestore = firestore.FirebaseFirestore.instance;

  /// Returns a stream of products with optional filtering and sorting
  /// 
  /// [farmerId] - If provided, returns only products from this farmer
  /// [category] - If provided, filters products by category
  /// [sortBy] - Sorting option ('Newest First', 'Price: Low to High', 'Price: High to Low')
  Stream<List<model.Product>> getProductsStream({
    String? category,
    String sortBy = 'Newest First',
    String? farmerId,
  }) {
    try {
      firestore.Query query = _firestore.collection('products');
      
      // Apply filters
      if (farmerId != null) {
        query = query.where('farmerId', isEqualTo: farmerId);
      }
      
      if (category != null && category != 'All' && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      // Apply sorting
      if (sortBy == 'Price: Low to High') {
        query = query.orderBy('price', descending: false);
      } else if (sortBy == 'Price: High to Low') {
        query = query.orderBy('price', descending: true);
      } else {
        // Default: Newest First
        query = query.orderBy('createdAt', descending: true);
      }

      return query.snapshots().map((snapshot) {
        return snapshot.docs.map((doc) => model.Product.fromFirestore(doc as firestore.DocumentSnapshot<Map<String, dynamic>>, null)).toList();
      });
    } catch (e) {
      print('Error in getProductsStream: $e');
      rethrow;
    }
  }

  Future<void> addProduct(model.Product product, String farmerId) async {
    try {
      final currentUser = auth.FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');
      
      // Get farmer's display name or use email as fallback
      final String farmerName = currentUser.displayName ?? 
                              currentUser.email?.split('@').first ?? 
                              'Local Farmer';
      
      final newProductData = product.toMap();
      newProductData['farmerId'] = farmerId;
      newProductData['farmer'] = farmerName; // Set the farmer's name
      newProductData['createdAt'] = firestore.FieldValue.serverTimestamp();
      newProductData['updatedAt'] = firestore.FieldValue.serverTimestamp();
      
      // Add the product to Firestore
      await _firestore.collection('products').add(newProductData);
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  Future<void> updateProduct(String productId, model.Product product) async {
    try {
      final updateData = product.toMap();
      updateData['updatedAt'] = firestore.FieldValue.serverTimestamp();
      await _firestore.collection('products').doc(productId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }
}