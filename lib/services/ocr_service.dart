import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import '../models/template_field_model.dart';

class OcrResult {
  final bool success;
  final String text;
  final String? error;

  OcrResult({required this.success, this.text = '', this.error});
}

class FieldExtractionResult {
  final String fieldLabel;
  final String extractedText;
  final bool success;

  FieldExtractionResult({
    required this.fieldLabel,
    required this.extractedText,
    required this.success,
  });
}

class OcrService {
  static final OcrService _instance = OcrService._internal();
  factory OcrService() => _instance;
  OcrService._internal();

  static Uint8List _processImageIsolate(Uint8List imageBytes) {
    img.Image? image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;

    image = img.bakeOrientation(image);

    if (image.width < 2000) {
      image = img.copyResize(
        image,
        width: 2000,
        interpolation: img.Interpolation.cubic,
      );
    }

    image = img.grayscale(image);

    image = img.adjustColor(image, contrast: 1.3, brightness: 1.1);

    return Uint8List.fromList(img.encodePng(image));
  }

  Future<File?> _preprocessImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final processedBytes = await compute(_processImageIsolate, bytes);

      final tempDir = await getTemporaryDirectory();
      final tempPath =
          '${tempDir.path}/processed_${DateTime.now().millisecondsSinceEpoch}.png';
      final tempFile = File(tempPath);
      await tempFile.writeAsBytes(processedBytes);
      return tempFile;
    } catch (e) {
      return null;
    }
  }

  Future<OcrResult> extractTextFromImage(File imageFile) async {
    File? processedFile;
    try {
      if (!await imageFile.exists()) {
        return OcrResult(success: false, error: 'ملف الصورة غير موجود');
      }

      processedFile = await _preprocessImage(imageFile);
      final fileToUse = processedFile ?? imageFile;

      final text = await FlutterTesseractOcr.extractText(
        fileToUse.path,
        language: 'ara+eng',
        args: {"psm": "6", "oem": "3", "preserve_interword_spaces": "1"},
      );

      return OcrResult(success: true, text: text.trim());
    } catch (e) {
      return OcrResult(
        success: false,
        error: 'فشل في استخراج النص: ${e.toString()}',
      );
    } finally {
      if (processedFile != null) {
        try {
          await processedFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<OcrResult> extractTextFromRect(
    File imageFile,
    TemplateFieldModel field,
  ) async {
    File? tempFile;
    try {
      if (!await imageFile.exists()) {
        return OcrResult(success: false, error: 'ملف الصورة غير موجود');
      }

      final bytes = await imageFile.readAsBytes();
      final processedBytes = await compute((List<dynamic> args) {
        final Uint8List inputBytes = args[0];
        final TemplateFieldModel f = args[1];

        img.Image? originalImage = img.decodeImage(inputBytes);
        if (originalImage == null) return null;

        originalImage = img.bakeOrientation(originalImage);

        final int imgWidth = originalImage.width;
        final int imgHeight = originalImage.height;

        final int x = (f.left * imgWidth).round();
        final int y = (f.top * imgHeight).round();
        final int w = (f.width * imgWidth).round();
        final int h = (f.height * imgHeight).round();

        final int safeX = x.clamp(0, imgWidth - 1);
        final int safeY = y.clamp(0, imgHeight - 1);
        final int safeW = w.clamp(1, imgWidth - safeX);
        final int safeH = h.clamp(1, imgHeight - safeY);

        img.Image croppedImage = img.copyCrop(
          originalImage,
          x: safeX,
          y: safeY,
          width: safeW,
          height: safeH,
        );

        if (croppedImage.height < 300) {
          final double scale = 300 / croppedImage.height;
          croppedImage = img.copyResize(
            croppedImage,
            height: 300,
            width: (croppedImage.width * scale).round(),
            interpolation: img.Interpolation.cubic,
          );
        }

        croppedImage = img.grayscale(croppedImage);
        croppedImage = img.adjustColor(
          croppedImage,
          contrast: 1.5,
          brightness: 1.1,
        );

        return Uint8List.fromList(img.encodePng(croppedImage));
      }, [bytes, field]);

      if (processedBytes == null) {
        return OcrResult(success: false, error: 'فشل في معالجة الصورة');
      }

      final tempDir = await getTemporaryDirectory();
      final tempPath =
          '${tempDir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.png';
      tempFile = File(tempPath);
      await tempFile.writeAsBytes(processedBytes);

      final text = await FlutterTesseractOcr.extractText(
        tempPath,
        language: 'ara+eng',
        args: {"psm": "7", "oem": "3", "preserve_interword_spaces": "1"},
      );

      return OcrResult(success: true, text: text.trim());
    } catch (e) {
      return OcrResult(
        success: false,
        error: 'فشل في استخراج النص من المنطقة: ${e.toString()}',
      );
    } finally {
      if (tempFile != null) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<List<FieldExtractionResult>> extractFieldsFromTemplate(
    File imageFile,
    List<TemplateFieldModel> fields,
  ) async {
    final results = <FieldExtractionResult>[];

    for (final field in fields) {
      try {
        final result = await extractTextFromRect(imageFile, field);
        results.add(
          FieldExtractionResult(
            fieldLabel: field.label,
            extractedText: result.text,
            success: result.success,
          ),
        );
      } catch (e) {
        results.add(
          FieldExtractionResult(
            fieldLabel: field.label,
            extractedText: '',
            success: false,
          ),
        );
      }
    }

    return results;
  }

  Map<String, String> resultsToMap(List<FieldExtractionResult> results) {
    final map = <String, String>{};
    for (final result in results) {
      map[result.fieldLabel] = result.extractedText;
    }
    return map;
  }
}
