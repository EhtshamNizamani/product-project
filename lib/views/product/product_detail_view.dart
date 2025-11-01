import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/config/app_colors.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/data/models/product_model.dart';
import 'package:zyneventures/viewmodels/product_viewmodel.dart';
import 'package:zyneventures/views/product/add_edit_product_view.dart';
import 'package:zyneventures/views/product/widgets/details_product_image_section.dart';
import 'widgets/product_info_section.dart';
import 'widgets/delete_confirmation_dialog.dart';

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
print(result?.imageUrl??"ts");
    if (result != null) {
      setState(() {
        _currentProduct = result;
      });
    }
  }

  Future<void> _onDeletePressed() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteConfirmationDialog(),
    );

    if (confirmed == true && context.mounted) {
      try {
        await context.read<ProductViewModel>().deleteProduct(
          _currentProduct.id!,
        );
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
        title: CustomTextWidget(
          text: _currentProduct.name,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _navigateToEdit),
          IconButton(
            icon: const Icon(Icons.delete,color: AppColors.red,),
            onPressed: _onDeletePressed,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DetailsProductImageSection(
              id: _currentProduct.id!,
              imageUrl: _currentProduct.imageUrl,
            ),
            ProductInfoSection(product: _currentProduct),
          ],
        ),
      ),
    );
  }
}
