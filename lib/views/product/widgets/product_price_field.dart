
import 'package:flutter/material.dart';
import 'package:zyneventures/core/widgets/custom_text_field.dart';

class ProductPriceField extends StatelessWidget {
  final TextEditingController controller;

  const ProductPriceField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      hintText: 'Price',
      prefixIcon: Icons.attach_money,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Price is required";
        }
        if (double.tryParse(value) == null) {
          return "Enter a valid number";
        }
        return null;
      },
    );
  }
}
