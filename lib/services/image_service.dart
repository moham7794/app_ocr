import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

class ImagePickResult {
  final bool success;
  final File? file;
  final String? error;

  ImagePickResult({required this.success, this.file, this.error});
}

class ImageService {
  final ImagePicker _picker = ImagePicker();

  static final ImageService _instance = ImageService._internal();
  factory ImageService() => _instance;
  ImageService._internal();

  Future<ImagePickResult> pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 100,
        maxWidth: 4000,
        maxHeight: 4000,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image == null) {
        return ImagePickResult(success: false, error: 'لم يتم التقاط صورة');
      }

      return ImagePickResult(success: true, file: File(image.path));
    } catch (e) {
      return ImagePickResult(
        success: false,
        error: 'فشل في فتح الكاميرا: ${e.toString()}',
      );
    }
  }

  Future<ImagePickResult> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
        maxWidth: 4000,
        maxHeight: 4000,
      );

      if (image == null) {
        return ImagePickResult(success: false, error: 'لم يتم اختيار صورة');
      }

      return ImagePickResult(success: true, file: File(image.path));
    } catch (e) {
      return ImagePickResult(
        success: false,
        error: 'فشل في فتح المعرض: ${e.toString()}',
      );
    }
  }

  Future<ImagePickResult> scanDocument() async {
    try {
      final options = DocumentScannerOptions(
        documentFormat: DocumentFormat.jpeg,
        mode: ScannerMode.full,
        pageLimit: 1,
        isGalleryImport: true,
      );

      final scanner = DocumentScanner(options: options);
      final result = await scanner.scanDocument();

      if (result.images.isNotEmpty) {
        return ImagePickResult(success: true, file: File(result.images.first));
      } else {
        return ImagePickResult(success: false, error: 'تم إلغاء المسح الضوئي');
      }
    } catch (e) {
      return ImagePickResult(
        success: false,
        error: 'فشل في المسح الضوئي: ${e.toString()}',
      );
    }
  }

  Future<String?> saveImagePermanently(File tempFile, {String? prefix}) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/images');

      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${prefix ?? 'doc'}_$timestamp.jpg';
      final savedPath = '${imagesDir.path}/$fileName';

      await tempFile.copy(savedPath);

      return savedPath;
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
