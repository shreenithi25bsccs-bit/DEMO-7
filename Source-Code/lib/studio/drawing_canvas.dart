import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// One continuous line drawn with a mouse, stylus or finger.
class DrawStroke {
  DrawStroke({
    required this.points,
    required this.color,
    required this.width,
    required this.eraser,
  });

  final List<Offset> points;
  final Color color;
  final double width;
  final bool eraser;
}

class DrawingPainter extends CustomPainter {
  DrawingPainter({
    required this.strokes,
    required this.current,
    required this.paperColor,
    required this.showDots,
    required this.revision,
  });

  final List<DrawStroke> strokes;
  final DrawStroke? current;
  final Color paperColor;
  final bool showDots;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paperColor);

    if (showDots) {
      final dotColor = paperColor.computeLuminance() > 0.5
          ? const Color(0x18000000)
          : const Color(0x1AFFFFFF);
      const spacing = 28.0;
      final dotPaint = Paint()..color = dotColor;
      for (double x = spacing; x < size.width; x += spacing) {
        for (double y = spacing; y < size.height; y += spacing) {
          canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
        }
      }
    }

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }
    if (current != null) _drawStroke(canvas, current!);
  }

  void _drawStroke(Canvas canvas, DrawStroke stroke) {
    final paint = Paint()
      ..color = stroke.eraser ? paperColor : stroke.color
      ..strokeWidth = stroke.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (stroke.points.length == 1) {
      canvas.drawCircle(stroke.points.first, stroke.width / 2, Paint()..color = paint.color);
    } else {
      canvas.drawPoints(ui.PointMode.polygon, stroke.points, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter old) =>
      old.revision != revision ||
      old.strokes != strokes ||
      old.current != current ||
      old.paperColor != paperColor ||
      old.showDots != showDots;
}

/// Listener-based canvas: works smoothly with mouse drag on desktop/web and touch on mobile.
class DrawingCanvas extends StatefulWidget {
  const DrawingCanvas({
    super.key,
    required this.strokes,
    required this.current,
    required this.revision,
    required this.paperColor,
    required this.showDots,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
  });

  final List<DrawStroke> strokes;
  final DrawStroke? current;
  final int revision;
  final Color paperColor;
  final bool showDots;
  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;

  @override
  State<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<DrawingCanvas> {
  int? _activePointer;
  Offset? _lastPoint;

  void _onDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse && event.buttons != 1) return;
    _activePointer = event.pointer;
    _lastPoint = event.localPosition;
    widget.onStart(event.localPosition);
  }

  void _onMove(PointerMoveEvent event) {
    if (_activePointer != event.pointer) return;
    if (event.kind == PointerDeviceKind.mouse && event.buttons == 0) {
      _onEnd(event);
      return;
    }
    final point = event.localPosition;
    if (_lastPoint != null && (point - _lastPoint!).distance < 1.2) return;
    _lastPoint = point;
    widget.onUpdate(point);
  }

  void _onEnd(PointerEvent event) {
    if (_activePointer != event.pointer) return;
    _activePointer = null;
    _lastPoint = null;
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.precise,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _onDown,
        onPointerMove: _onMove,
        onPointerUp: _onEnd,
        onPointerCancel: _onEnd,
        child: CustomPaint(
          size: Size.infinite,
          painter: DrawingPainter(
            strokes: widget.strokes,
            current: widget.current,
            paperColor: widget.paperColor,
            showDots: widget.showDots,
            revision: widget.revision,
          ),
        ),
      ),
    );
  }
}
