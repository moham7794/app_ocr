import 'package:flutter/material.dart';
import '../models/template_field_model.dart';
import '../helpers/app_constants.dart';

class BoundingBoxPainter extends CustomPainter {
  final List<TemplateFieldModel> fields;
  final int? selectedIndex;
  final Rect? currentDrawingRect;
  final Size imageSize;
  final Rect displayRect;

  BoundingBoxPainter({
    required this.fields,
    this.selectedIndex,
    this.currentDrawingRect,
    required this.imageSize,
    required this.displayRect,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (displayRect == Rect.zero) return;

    for (int i = 0; i < fields.length; i++) {
      final field = fields[i];
      final isSelected = i == selectedIndex;

      final rect = Rect.fromLTWH(
        displayRect.left + (field.left * displayRect.width),
        displayRect.top + (field.top * displayRect.height),
        field.width * displayRect.width,
        field.height * displayRect.height,
      );

      _drawBox(canvas, rect, field.label, isSelected);
    }

    if (currentDrawingRect != null) {
      _drawBox(canvas, currentDrawingRect!, '', false, isDrawing: true);
    }
  }

  void _drawBox(
    Canvas canvas,
    Rect rect,
    String label,
    bool isSelected, {
    bool isDrawing = false,
  }) {
    final fillPaint =
        Paint()
          ..color =
              isSelected
                  ? AppConstants.selectedBoxColor.withOpacity(0.2)
                  : AppConstants.boxFillColor
          ..style = PaintingStyle.fill;

    final strokePaint =
        Paint()
          ..color =
              isSelected
                  ? AppConstants.selectedBoxColor
                  : isDrawing
                  ? Colors.green
                  : AppConstants.boxColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 3.0 : 2.0;

    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, strokePaint);

    if (label.isNotEmpty && !isDrawing) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      textPainter.layout();

      final labelRect = Rect.fromLTWH(
        rect.left,
        rect.top - 20,
        textPainter.width + 8,
        20,
      );

      final labelBgPaint =
          Paint()
            ..color =
                isSelected
                    ? AppConstants.selectedBoxColor
                    : AppConstants.boxColor;

      canvas.drawRect(labelRect, labelBgPaint);

      textPainter.paint(canvas, Offset(rect.left + 4, rect.top - 18));
    }
  }

  @override
  bool shouldRepaint(covariant BoundingBoxPainter oldDelegate) {
    return oldDelegate.fields != fields ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.currentDrawingRect != currentDrawingRect;
  }
}
