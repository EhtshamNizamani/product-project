import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads an image to Firebase Storage and returns its download URL
  Future<String> uploadProductImage({
    required File imageFile,
    required String productId,
  }) async {
    try {
      // Create a unique filename using the current timestamp
      final String fileName = 'products/$productId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final Reference ref = _storage.ref().child(fileName);
      
      // Upload the image file to Firebase Storage
      final UploadTask uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
        ),
      );

      // Wait for the upload to complete
      final TaskSnapshot taskSnapshot = await uploadTask;
      
      // Get the download URL of the uploaded image
      final String downloadUrl = await taskSnapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Image upload failed: $e');
    }
  }

  /// Deletes an old image from Firebase Storage
  Future<void> deleteProductImage(String imageUrl) async {
    try {
      if (imageUrl.isNotEmpty) {
        final Reference ref = _storage.refFromURL(imageUrl);
        await ref.delete();
      }
    } catch (e) {
      print('Image delete failed: $e');
    }
  }
}
