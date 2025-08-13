import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:agrimarket_hub/utils/cloudinary_service.dart';
import '../models/product.dart' as model;
import '../services/product_service.dart';
import 'post_product_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ProductService _productService = ProductService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;
  String? _errorMessage;
  

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // The StreamBuilder will handle the actual data loading
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load products: $e';
      });
    }
  }

  Future<void> _deleteProduct(String productId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _productService.deleteProduct(productId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Product deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete product: $e')),
          );
        }
      }
    }
  }

  void _navigateToEditProduct(model.Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PostProductPage(
          key: ValueKey('edit_${product.id}'),
          productToEdit: product,
        ),
      ),
    ).then((_) => _loadProducts());
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProducts,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PostProductPage(
                                key: ValueKey('add_product'),
                                productToEdit: null,
                              ),
                            ),
                          ).then((_) => _loadProducts());
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Product'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: StreamBuilder<List<model.Product>>(
                          stream: _productService.getProductsStream(
                            farmerId: currentUser?.uid,
                            sortBy: 'Newest First',
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            if (snapshot.hasError) {
                              return Center(
                                child: Text('Error: ${snapshot.error}'),
                              );
                            }

                            final products = snapshot.data ?? [];

                            if (products.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No products found.\nTap the + button to add your first product!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16),
                                ),
                              );
                            }

                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                border: TableBorder.all(color: Colors.teal, width: 1),
                                headingRowColor: WidgetStateProperty.all(Colors.teal.shade100),
                                columns: const [
                                  DataColumn(label: Text('Image', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Price', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                                ],
                                rows: products.map((product) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        product.imageUrl != null && product.imageUrl!.isNotEmpty
                                            ? Image.network(
                                                product.imageUrl!,
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                                loadingBuilder: (context, child, loadingProgress) {
                                                  if (loadingProgress == null) return child;
                                                  return const SizedBox(
                                                    width: 50,
                                                    height: 50,
                                                    child: Center(child: CircularProgressIndicator()),
                                                  );
                                                },
                                                errorBuilder: (context, error, stackTrace) => 
                                                    const Icon(Icons.broken_image, size: 30, color: Colors.grey),
                                              )
                                            : const Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
                                      ),
                                      DataCell(Text(product.productName)),
                                      DataCell(Text(product.category)),
                                      DataCell(Text('TZS ${product.price.toStringAsFixed(2)}')),
                                      DataCell(Text('${product.quantity} ${_getQuantityUnit(product.category)}')),
                                      DataCell(
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit, color: Colors.blue),
                                              onPressed: () => _navigateToEditProduct(product),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, color: Colors.red),
                                              onPressed: () => _deleteProduct(product.id),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  // Function to pick and upload image to Cloudinary
  Future<String?> _pickAndUploadImage() async {
    try {
      setState(() => _isLoading = true);
      final imageUrl = await CloudinaryService.pickAndUploadImage();
      
      if (imageUrl != null) {
        return imageUrl;
      }
      return null;
    } catch (e) {
      debugPrint('Error picking/uploading image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image: $e')),
        );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getQuantityUnit(String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
      case 'fruits':
        return 'kg';
      case 'grains':
        return 'kg';
      case 'dairy':
        return 'ltr';
      case 'meat':
        return 'kg';
      default:
        return 'unit';
    }
  }
}