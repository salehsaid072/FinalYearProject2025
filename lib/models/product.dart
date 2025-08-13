import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String productName;
  final String category;
  final double price;
  final int quantity;
  final String description;
  final String? imageUrl; // Store Cloudinary image URL
  final String farmer;
  final String location;
  final String farmerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.productName,
    required this.category,
    required this.price,
    required this.quantity,
    required this.description,
    this.imageUrl,
    this.farmer = 'Local Farmer',
    this.location = 'N/A',
    required this.farmerId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productName': productName,
      'category': category,
      'price': price,
      'quantity': quantity,
      'description': description,
      'imageUrl': imageUrl,
      'farmer': farmer,
      'location': location,
      'farmerId': farmerId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      productName: map['productName'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      farmer: map['farmer'] ?? 'Local Farmer',
      location: map['location'] ?? 'N/A',
      farmerId: map['farmerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory Product.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return Product(
      id: snapshot.id,
      productName: data?['productName'] ?? '',
      category: data?['category'] ?? '',
      price: (data?['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (data?['quantity'] as num?)?.toInt() ?? 0,
      description: data?['description'] ?? '',
      imageUrl: data?['imageUrl'],
      farmer: data?['farmer'] ?? 'Local Farmer',
      location: data?['location'] ?? 'N/A',
      farmerId: data?['farmerId'] ?? '',
      createdAt: (data?['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data?['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Product copyWith({
    String? id,
    String? productName,
    String? category,
    double? price,
    int? quantity,
    String? description,
    String? imageUrl,
    String? farmer,
    String? location,
    String? farmerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      farmer: farmer ?? this.farmer,
      location: location ?? this.location,
      farmerId: farmerId ?? this.farmerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
