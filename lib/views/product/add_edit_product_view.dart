import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/config/app_colors.dart';
import 'package:zyneventures/core/services/snackbar_service.dart';
import 'package:zyneventures/core/widgets/custom_button.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/data/models/product_model.dart';
import 'package:zyneventures/data/repositories/auth_repository.dart';
import 'package:zyneventures/locator.dart';
import 'package:zyneventures/viewmodels/product_viewmodel.dart';
import 'package:zyneventures/views/product/widgets/image_picker.dart';
import 'package:zyneventures/views/product/widgets/product_description_field.dart';
import 'package:zyneventures/views/product/widgets/product_name_field.dart';
import 'package:zyneventures/views/product/widgets/product_price_field.dart';

class AddEditProductView extends StatelessWidget {
  final Product? product;
  const AddEditProductView({super.key, this.product});

  @override
  Widget build(BuildContext context) {
    return _AddEditProductViewBody(product: product);
  }
}

class _AddEditProductViewBody extends StatefulWidget {
  final Product? product;
  const _AddEditProductViewBody({this.product});

  @override
  State<_AddEditProductViewBody> createState() =>
      _AddEditProductViewBodyState();
}

class _AddEditProductViewBodyState extends State<_AddEditProductViewBody> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  File? _selectedImage;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.product?.description ?? '',
    );
    _priceController = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // Pick image from gallery
  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() => _selectedImage = File(pickedFile.path));
      }
    } catch (e) {
      SnackbarService.show(
        "Failed to pick image: $e",
        backgroundColor: Colors.red,
      );
    }
  }

  // Show image picker bottom sheet
  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: const Icon(Icons.photo_library),
        title: const CustomTextWidget(text: 'Pick from gallery'),
        onTap: () {
          Navigator.pop(context);
          _pickImage();
        },
      ),
    );
  }

  // Submit form
  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<ProductViewModel>();
    final price = double.tryParse(_priceController.text);

    if (price == null) {
      SnackbarService.show("Enter a valid price", backgroundColor: Colors.red);
      return;
    }

    if (!_isEditMode && _selectedImage == null) {
      SnackbarService.show(
        "Select a product image",
        backgroundColor: Colors.red,
      );
      return;
    }
    late Product updatedProduct;
    try {
     if (_isEditMode) {
  updatedProduct = Product(
    id: widget.product!.id,
    name: _nameController.text.trim(),
    description: _descriptionController.text.trim(),
    price: price,
    createdBy: widget.product!.createdBy,
    imageUrl: widget.product!.imageUrl,
  );
  
  // ✅ Ab viewModel se updated product mil jayega (new imageUrl ke saath)
  updatedProduct = await viewModel.updateProduct(
    updatedProduct,
    newImageFile: _selectedImage,
  );
      } else {
        final currentUser = locator<AuthRepository>().currentUser;
        if (currentUser == null) throw Exception("Must be logged in");

        final newProduct = Product(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          createdBy: currentUser.uid,
        );
        await viewModel.addProduct(newProduct, imageFile: _selectedImage);
      }

      if (mounted) {
        if (_isEditMode) {
          print(" this is updated product link ${updatedProduct.imageUrl}");
          Navigator.pop(context, updatedProduct); // send updated product back
        } else {
          Navigator.pop(context); // just pop when adding new product
        }

        SnackbarService.show(
          _isEditMode ? "Product updated!" : "Product added!",
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      SnackbarService.show(e.toString(), backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.watch<ProductViewModel>().isAddingProduct ||
        context.watch<ProductViewModel>().isUpdatingProduct;

    return Scaffold(
      appBar: AppBar(
        title: CustomTextWidget(
          text: _isEditMode ? 'Edit Product' : 'Add Product',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ImagePickerWidget(
                selectedImage: _selectedImage,
                existingImageUrl: _isEditMode ? widget.product?.imageUrl : null,
                onTap: _showImagePicker,
              ),
              const SizedBox(height: 24),
              ProductNameField(controller: _nameController),
              const SizedBox(height: 20),
              ProductDescriptionField(controller: _descriptionController),
              const SizedBox(height: 20),
              ProductPriceField(controller: _priceController),
              const SizedBox(height: 40),
              CustomButton(
                text: _isEditMode ? 'Save Changes' : 'Add Product',
                onPressed: _submitForm,
                isLoading: isLoading,
                backgroundColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
