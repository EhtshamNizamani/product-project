
import 'package:flutter/material.dart';
import 'package:zyneventures/core/services/validation_service.dart';
import 'package:zyneventures/core/widgets/custom_text_field.dart';

class ProductNameField extends StatelessWidget {
  final TextEditingController controller;

  const ProductNameField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      hintText: 'Product Name',
      prefixIcon: Icons.shopping_bag_outlined,
      validator: (value) =>
          ValidationService.requiredField(value, fieldName: "Name"),
    );
  }
}
