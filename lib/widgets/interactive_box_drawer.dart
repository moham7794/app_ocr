import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/template_field_model.dart';
import 'bounding_box_painter.dart';

class InteractiveBoxDrawer extends StatefulWidget {
  final File imageFile;
  final List<TemplateFieldModel> fields;
  final Function(TemplateFieldModel) onFieldAdded;
  final Function(int) onFieldSelected;
  final Function(int) onFieldDeleted;
  final int? selectedFieldIndex;

  const InteractiveBoxDrawer({
    super.key,
    required this.imageFile,
    required this.fields,
    required this.onFieldAdded,
    required this.onFieldSelected,
    required this.onFieldDeleted,
    this.selectedFieldIndex,
  });

  @override
  State<InteractiveBoxDrawer> createState() => _InteractiveBoxDrawerState();
}

class _InteractiveBoxDrawerState extends State<InteractiveBoxDrawer> {
  Offset? _startPoint;
  Offset? _endPoint;
  Size _widgetSize = Size.zero;
  Size _imageNaturalSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _resolveImageSize();
  }

  @override
  void didUpdateWidget(covariant InteractiveBoxDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageFile.path != widget.imageFile.path) {
      _resolveImageSize();
    }
  }

  void _resolveImageSize() {
    final Image image = Image.file(widget.imageFile);
    final Completer<Size> completer = Completer<Size>();
    image.image
        .resolve(const ImageConfiguration())
        .addListener(
          ImageStreamListener((ImageInfo info, bool _) {
            if (!completer.isCompleted) {
              completer.complete(
                Size(info.image.width.toDouble(), info.image.height.toDouble()),
              );
            }
          }),
        );

    completer.future.then((size) {
      if (mounted) {
        setState(() {
          _imageNaturalSize = size;
        });
      }
    });
  }

  Rect? get _currentRect {
    if (_startPoint == null || _endPoint == null) return null;
    return Rect.fromPoints(_startPoint!, _endPoint!);
  }

  Rect _calculateImageRect() {
    if (_widgetSize == Size.zero || _imageNaturalSize == Size.zero) {
      return Rect.zero;
    }

    final double widgetAspect = _widgetSize.width / _widgetSize.height;
    final double imageAspect =
        _imageNaturalSize.width / _imageNaturalSize.height;

    double drawWidth, drawHeight;
    if (widgetAspect > imageAspect) {
      drawHeight = _widgetSize.height;
      drawWidth = drawHeight * imageAspect;
    } else {
      drawWidth = _widgetSize.width;
      drawHeight = drawWidth / imageAspect;
    }

    final double x = (_widgetSize.width - drawWidth) / 2;
    final double y = (_widgetSize.height - drawHeight) / 2;

    return Rect.fromLTWH(x, y, drawWidth, drawHeight);
  }

  void _onPanStart(DragStartDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    final localPosition = box.globalToLocal(details.globalPosition);
    final imageRect = _calculateImageRect();

    if (imageRect.contains(localPosition)) {
      setState(() {
        _startPoint = localPosition;
        _endPoint = localPosition;
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || _startPoint == null) return;

    final localPosition = box.globalToLocal(details.globalPosition);
    final imageRect = _calculateImageRect();

    final clampedPosition = Offset(
      localPosition.dx.clamp(imageRect.left, imageRect.right),
      localPosition.dy.clamp(imageRect.top, imageRect.bottom),
    );

    setState(() {
      _endPoint = clampedPosition;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_startPoint == null || _endPoint == null) return;

    final rect = _currentRect!;
    final imageRect = _calculateImageRect();

    if (rect.width < 5 || rect.height < 5) {
      setState(() {
        _startPoint = null;
        _endPoint = null;
      });
      return;
    }

    final normalizedField = TemplateFieldModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: '',
      left: (rect.left - imageRect.left) / imageRect.width,
      top: (rect.top - imageRect.top) / imageRect.height,
      width: rect.width / imageRect.width,
      height: rect.height / imageRect.height,
    );

    widget.onFieldAdded(normalizedField);

    setState(() {
      _startPoint = null;
      _endPoint = null;
    });
  }

  void _onTapUp(TapUpDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    final localPosition = box.globalToLocal(details.globalPosition);
    final imageRect = _calculateImageRect();

    for (int i = 0; i < widget.fields.length; i++) {
      final field = widget.fields[i];
      final rect = Rect.fromLTWH(
        imageRect.left + (field.left * imageRect.width),
        imageRect.top + (field.top * imageRect.height),
        field.width * imageRect.width,
        field.height * imageRect.height,
      );

      if (rect.contains(localPosition)) {
        widget.onFieldSelected(i);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            if (_widgetSize != size) {
              setState(() => _widgetSize = size);
            }
          }
        });

        return GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          onTapUp: _onTapUp,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(widget.imageFile, fit: BoxFit.contain),
              if (_widgetSize != Size.zero && _imageNaturalSize != Size.zero)
                Positioned.fill(
                  child: CustomPaint(
                    painter: BoundingBoxPainter(
                      fields: widget.fields,
                      selectedIndex: widget.selectedFieldIndex,
                      currentDrawingRect: _currentRect,
                      imageSize: _imageNaturalSize,
                      displayRect: _calculateImageRect(),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
