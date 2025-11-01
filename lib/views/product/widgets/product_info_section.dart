import 'package:flutter/material.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/data/models/product_model.dart';

class ProductInfoSection extends StatelessWidget {
  final Product product;
  const ProductInfoSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextWidget(
            text: product.name,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 8),
          CustomTextWidget(
            text: '\$${product.price.toStringAsFixed(2)}',
            color: Colors.indigo,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 16),
          const CustomTextWidget(
            text: 'Description',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 8),
          CustomTextWidget(
            text: product.description,
            fontSize: 16,
          ),
        ],
      ),
    );
  }
}
