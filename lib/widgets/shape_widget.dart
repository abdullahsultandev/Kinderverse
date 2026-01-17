import 'package:flutter/material.dart';


Widget buildVisualOption(String label) {
  switch (label.toLowerCase()) {
    case 'circle':
      return _shapeContainer(BoxShape.circle, Colors.orange);
    case 'square':
      return _shapeContainer(BoxShape.rectangle, Colors.purple);
    case 'triangle':
      return CustomPaint(size: Size(60, 60), painter: TrianglePainter());
    case 'red':
      return _colorBox(Colors.red);
    case 'blue':
      return _colorBox(Colors.blue);
    case 'green':
      return _colorBox(Colors.green);
    case 'yellow':             // ← newly added
      return _colorBox(Colors.yellow);
    default:
      return Text(label, style: TextStyle(fontSize: 20));
  }
}


Widget _shapeContainer(BoxShape shape, Color color) {
  return Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(
      color: color,
      shape: shape,
    ),
  );
}


Widget _colorBox(Color color) {
  return Container(
    width: 60,
    height: 60,
    color: color,
  );
}


class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.green;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
