
import 'package:flutter/material.dart';
import 'package:zyneventures/core/services/validation_service.dart';
import 'package:zyneventures/core/widgets/custom_text_field.dart';

class ProductDescriptionField extends StatelessWidget {
  final TextEditingController controller;

  const ProductDescriptionField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      hintText: 'Product Description',
      prefixIcon: Icons.description_outlined,
      maxLines: 4,
      validator: (value) =>
          ValidationService.requiredField(value, fieldName: "Description"),
    );
  }
}
