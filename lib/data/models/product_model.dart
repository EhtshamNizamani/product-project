import 'package:cloud_firestore/cloud_firestore.dart';

///
class Product {
  final String? id;
  final String name;
  final String description;
  final double price;
  final String createdBy;
  final String? imageUrl; // URL to the image in Firebase Storage

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.createdBy,
    this.imageUrl, // Optional since some products might not have images
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'createdBy': createdBy,
      'imageUrl': imageUrl, // Include imageUrl in the map
    };
  }

  factory Product.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    print(data);
    return Product(
      id: doc.id,
      name: data?['name'] ?? '',
      description: data?['description'] ?? '',
      price: (data?['price'] ?? 0.0).toDouble(),
      createdBy: data?['createdBy'] ?? '',
      imageUrl: data?['imageUrl'], // Get imageUrl from Firestore
    );
  }
}