import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class DaisyTribute extends StatelessWidget {
  const DaisyTribute({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Daisy tribute',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _DaisyPainter()),
        ),
      ),
    );
  }
}

class _DaisyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalPaint = Paint()..color = const Color(0xFFFFFEF7);
    final centerPaint = Paint()..color = const Color(0xFFF4C95D);

    for (var index = 0; index < 8; index++) {
      final angle = index * math.pi / 4;
      canvas
        ..save()
        ..translate(
          center.dx + math.cos(angle) * size.width * .27,
          center.dy + math.sin(angle) * size.height * .27,
        )
        ..rotate(angle + math.pi / 2)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width * .32,
            height: size.height * .48,
          ),
          petalPaint,
        )
        ..restore();
    }

    canvas.drawCircle(center, size.shortestSide * .16, centerPaint);
  }

  @override
  bool shouldRepaint(covariant _DaisyPainter oldDelegate) => false;
}
