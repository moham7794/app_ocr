import 'package:hive/hive.dart';

part 'document_model.g.dart';

@HiveType(typeId: 2)
class DocumentModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String imagePath;

  @HiveField(3)
  final String fullText;

  @HiveField(4)
  final Map<String, String> extractedData;

  @HiveField(5)
  final String? categoryId;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final String? notes;

  DocumentModel({
    required this.id,
    required this.title,
    required this.imagePath,
    this.fullText = '',
    Map<String, String>? extractedData,
    this.categoryId,
    DateTime? createdAt,
    this.notes,
  }) : extractedData = extractedData ?? {},
       createdAt = createdAt ?? DateTime.now();

  DocumentModel copyWith({
    String? id,
    String? title,
    String? imagePath,
    String? fullText,
    Map<String, String>? extractedData,
    String? categoryId,
    DateTime? createdAt,
    String? notes,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      imagePath: imagePath ?? this.imagePath,
      fullText: fullText ?? this.fullText,
      extractedData: extractedData ?? this.extractedData,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  bool containsText(String query) {
    final lowerQuery = query.toLowerCase();
    return title.toLowerCase().contains(lowerQuery) ||
        fullText.toLowerCase().contains(lowerQuery) ||
        (notes?.toLowerCase().contains(lowerQuery) ?? false) ||
        extractedData.values.any((v) => v.toLowerCase().contains(lowerQuery));
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'fullText': fullText,
      'extractedData': extractedData,
      'categoryId': categoryId,
      'createdAt': createdAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      imagePath: json['imagePath'] ?? '',
      fullText: json['fullText'] ?? '',
      extractedData: Map<String, String>.from(json['extractedData'] ?? {}),
      categoryId: json['categoryId'],
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      notes: json['notes'],
    );
  }
}
