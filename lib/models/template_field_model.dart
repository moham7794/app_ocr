import 'package:hive/hive.dart';

part 'template_field_model.g.dart';

@HiveType(typeId: 0)
class TemplateFieldModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String label;

  @HiveField(2)
  final double left;

  @HiveField(3)
  final double top;

  @HiveField(4)
  final double width;

  @HiveField(5)
  final double height;

  TemplateFieldModel({
    required this.id,
    required this.label,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  Map<String, double> toAbsoluteRect(double imageWidth, double imageHeight) {
    return {
      'left': left * imageWidth,
      'top': top * imageHeight,
      'width': width * imageWidth,
      'height': height * imageHeight,
    };
  }

  TemplateFieldModel copyWith({
    String? id,
    String? label,
    double? left,
    double? top,
    double? width,
    double? height,
  }) {
    return TemplateFieldModel(
      id: id ?? this.id,
      label: label ?? this.label,
      left: left ?? this.left,
      top: top ?? this.top,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'left': left,
      'top': top,
      'width': width,
      'height': height,
    };
  }

  factory TemplateFieldModel.fromJson(Map<String, dynamic> json) {
    return TemplateFieldModel(
      id: json['id'] ?? '',
      label: json['label'] ?? '',
      left: (json['left'] ?? 0.0).toDouble(),
      top: (json['top'] ?? 0.0).toDouble(),
      width: (json['width'] ?? 0.0).toDouble(),
      height: (json['height'] ?? 0.0).toDouble(),
    );
  }
}
