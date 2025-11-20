import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload research paper file
  Future<String> uploadResearchPaper({
    required File file,
    required String researcherId,
    required String fileName,
  }) async {
    try {
      final String filePath = 'research_papers/$researcherId/$fileName';
      final Reference ref = _storage.ref().child(filePath);
      
      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload research paper: $e');
    }
  }

  // Upload profile image
  Future<String> uploadProfileImage({
    required File file,
    required String userId,
  }) async {
    try {
      final String filePath = 'profile_images/$userId.jpg';
      final Reference ref = _storage.ref().child(filePath);
      
      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  // Upload tender image
  Future<String> uploadTenderImage({
    required File file,
    required String tenderId,
    required String farmerId,
  }) async {
    try {
      final String filePath = 'tender_images/$farmerId/$tenderId.jpg';
      final Reference ref = _storage.ref().child(filePath);
      
      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload tender image: $e');
    }
  }

  // Delete file
  Future<void> deleteFile(String downloadUrl) async {
    try {
      final Reference ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  // Get file metadata
  Future<FullMetadata> getFileMetadata(String downloadUrl) async {
    try {
      final Reference ref = _storage.refFromURL(downloadUrl);
      return await ref.getMetadata();
    } catch (e) {
      throw Exception('Failed to get file metadata: $e');
    }
  }

  // Get download URL from path
  Future<String> getDownloadUrl(String filePath) async {
    try {
      final Reference ref = _storage.ref().child(filePath);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: $e');
    }
  }

  // Upload multiple files
  Future<List<String>> uploadMultipleFiles({
    required List<File> files,
    required String folderPath,
  }) async {
    try {
      final List<String> downloadUrls = [];
      
      for (int i = 0; i < files.length; i++) {
        final String filePath = '$folderPath/file_$i.jpg';
        final Reference ref = _storage.ref().child(filePath);
        
        final UploadTask uploadTask = ref.putFile(files[i]);
        final TaskSnapshot snapshot = await uploadTask;
        
        final String downloadUrl = await snapshot.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }
      
      return downloadUrls;
    } catch (e) {
      throw Exception('Failed to upload multiple files: $e');
    }
  }

  // Get file size
  Future<int> getFileSize(String downloadUrl) async {
    try {
      final Reference ref = _storage.refFromURL(downloadUrl);
      final FullMetadata metadata = await ref.getMetadata();
      return metadata.size ?? 0;
    } catch (e) {
      throw Exception('Failed to get file size: $e');
    }
  }
}