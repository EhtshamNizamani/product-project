
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:zyneventures/config/app_colors.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';

class ImagePickerWidget extends StatelessWidget {
  final File? selectedImage;
  final String? existingImageUrl;
  final VoidCallback onTap;

  const ImagePickerWidget({super.key, 
    required this.selectedImage,
    required this.onTap,
    this.existingImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary, width: 2),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade100,
        ),
        child: selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(selectedImage!, fit: BoxFit.cover),
              )
            : existingImageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(existingImageUrl!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 50,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  CustomTextWidget(
                    text: 'Tap to select image',
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
      ),
    );
  }
}
