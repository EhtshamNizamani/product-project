import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/data/models/product_model.dart';
import 'package:zyneventures/viewmodels/product_viewmodel.dart';
import 'package:zyneventures/views/product/add_edit_product_view.dart';
import 'package:zyneventures/views/product/widgets/product_image_section.dart';
import 'package:zyneventures/views/product/widgets/product_info_section.dart';

class ProductDetailView extends StatefulWidget {
  final Product product;
  const ProductDetailView({super.key, required this.product});

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  late Product _currentProduct;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
  }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditProductView(product: _currentProduct),
      ),
    );

    if (result != null) {
      setState(() => _currentProduct = result);
    }
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const CustomTextWidget(text: 'Delete Product'),
        content: const CustomTextWidget(
          text: 'Are you sure you want to delete this product?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const CustomTextWidget(text: 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const CustomTextWidget(text: 'Delete', color: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final viewModel = context.read<ProductViewModel>();
        await viewModel.deleteProduct(_currentProduct.id!);
        if (context.mounted) Navigator.of(context).pop();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: CustomTextWidget(text: 'Error deleting product: $e'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CustomTextWidget(text: _currentProduct.name),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _navigateToEdit),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteConfirmationDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImageSection(
              imageUrl: _currentProduct.imageUrl,
              productId: _currentProduct.id ,
            ),
            ProductInfoSection(product: _currentProduct),
          ],
        ),
      ),
    );
  }
}
