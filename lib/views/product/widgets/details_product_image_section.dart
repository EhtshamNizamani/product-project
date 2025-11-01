import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DetailsProductImageSection extends StatelessWidget {
  final String? id;
  final String? imageUrl;

  const DetailsProductImageSection({
    super.key,
    required this.id,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'product_image_$id',
      child: Container(
        height: 300,
        width: double.infinity,
        color: Colors.indigo.shade50,
        child: (imageUrl != null && imageUrl!.isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => const Center(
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
