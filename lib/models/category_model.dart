import 'package:hive/hive.dart';
import 'template_field_model.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? templateImagePath;

  @HiveField(3)
  final List<TemplateFieldModel> fields;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final String? description;

  CategoryModel({
    required this.id,
    required this.name,
    this.templateImagePath,
    List<TemplateFieldModel>? fields,
    DateTime? createdAt,
    this.description,
  }) : fields = fields ?? [],
       createdAt = createdAt ?? DateTime.now();

  CategoryModel copyWith({
    String? id,
    String? name,
    String? templateImagePath,
    List<TemplateFieldModel>? fields,
    DateTime? createdAt,
    String? description,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      templateImagePath: templateImagePath ?? this.templateImagePath,
      fields: fields ?? this.fields,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
    );
  }

  bool get hasTemplate => templateImagePath != null && fields.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'templateImagePath': templateImagePath,
      'fields': fields.map((f) => f.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'description': description,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      templateImagePath: json['templateImagePath'],
      fields:
          (json['fields'] as List<dynamic>?)
              ?.map((f) => TemplateFieldModel.fromJson(f))
              .toList() ??
          [],
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      description: json['description'],
    );
  }
}
