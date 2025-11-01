
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/data/models/product_model.dart';
import 'package:zyneventures/views/product/product_detail_view.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProductDetailView(product: product),
          ),
        );
      },
      child: Card(
        elevation: 2,
        child: Column(
          children: [
            Expanded(
              child: Hero(
                tag: 'product_image_${product.id}',
                child: Container(
                  color: Colors.indigo.shade50,
                  child:
                      product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(
                              Icons.shopping_bag,
                              size: 50,
                              color: Colors.indigo,
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.shopping_bag,
                            size: 50,
                            color: Colors.indigo,
                          ),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomTextWidget(text:
                product.name,
               fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
      ),
    );
  }
}