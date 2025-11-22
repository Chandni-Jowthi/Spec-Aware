import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload profile image
  Future<String> uploadProfileImage(String userId, File imageFile) async {
    try {
      final String fileName =
          'avatar_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final Reference ref = _storage
          .ref()
          .child('profiles')
          .child(userId)
          .child(fileName);

      final UploadTask uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  // Upload PDF export
  Future<String> uploadPdfExport(
    String userId,
    File pdfFile,
    String fileName,
  ) async {
    try {
      final Reference ref = _storage
          .ref()
          .child('exports')
          .child(userId)
          .child(fileName);

      final UploadTask uploadTask = ref.putFile(
        pdfFile,
        SettableMetadata(contentType: 'application/pdf'),
      );

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload PDF export: $e');
    }
  }

  // Delete file
  Future<void> deleteFile(String filePath) async {
    try {
      final Reference ref = _storage.ref(filePath);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  // Delete user's profile images
  Future<void> deleteUserProfileImages(String userId) async {
    try {
      final Reference ref = _storage.ref().child('profiles').child(userId);
      final ListResult result = await ref.listAll();

      for (Reference fileRef in result.items) {
        await fileRef.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete profile images: $e');
    }
  }

  // Delete user's exports
  Future<void> deleteUserExports(String userId) async {
    try {
      final Reference ref = _storage.ref().child('exports').child(userId);
      final ListResult result = await ref.listAll();

      for (Reference fileRef in result.items) {
        await fileRef.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete exports: $e');
    }
  }

  // Get download URL
  Future<String> getDownloadUrl(String filePath) async {
    try {
      final Reference ref = _storage.ref(filePath);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: $e');
    }
  }

  // Upload with progress tracking
  Stream<double> uploadFileWithProgress(String storagePath, File file) async* {
    try {
      final Reference ref = _storage.ref(storagePath);
      final UploadTask uploadTask = ref.putFile(file);

      await for (TaskSnapshot snapshot in uploadTask.snapshotEvents) {
        final double progress = snapshot.bytesTransferred / snapshot.totalBytes;
        yield progress;
      }
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }
}
