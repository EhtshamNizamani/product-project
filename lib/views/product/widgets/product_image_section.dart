import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductImageSection extends StatelessWidget {
  final String? imageUrl;
  final String? productId;

  const ProductImageSection({
    super.key,
    required this.imageUrl,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'product_image_$productId',
      child: Container(
        height: 300,
        width: double.infinity,
        color: Colors.indigo.shade50,
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) => const Center(
                  child: Icon(Icons.shopping_bag, size: 150, color: Colors.indigo),
                ),
              )
            : const Center(
                child: Icon(Icons.shopping_bag, size: 150, color: Colors.indigo),
              ),
      ),
    );
  }
}
