import 'package:flutter/material.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  const DeleteConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const CustomTextWidget(text: 'Delete Product'),
      content: const CustomTextWidget(
        text: 'Are you sure you want to delete this product?',
      ),
      actions: [
        TextButton(
          child: const CustomTextWidget(text: 'Cancel'),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        TextButton(
          child: const CustomTextWidget(text: 'Delete', color: Colors.red),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
