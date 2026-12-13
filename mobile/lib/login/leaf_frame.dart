import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Soft leaves growing in from the corners, framing the login screen.
/// Pure paint: no gestures, scales with the screen width.
class LeafFrame extends StatelessWidget {
  const LeafFrame({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: SizedBox.expand(child: CustomPaint(painter: _LeafPainter())),
    );
  }
}

/// One leaf, placed from an anchor given as a fraction of the screen.
/// [length] and [width] are fractions of the screen width; [angle] is in
/// degrees, clockwise from pointing right.
class _Leaf {
  const _Leaf(
    this.anchorX,
    this.anchorY,
    this.angle,
    this.length,
    this.width,
    this.alpha,
  );
  final double anchorX, anchorY, angle, length, width, alpha;
}

const _leaves = <_Leaf>[
  // Top left, fanning down and to the right (back to front).
  _Leaf(-.04, -.02, 14, .50, .085, .12),
  _Leaf(-.04, -.02, 70, .40, .08, .14),
  _Leaf(-.04, -.02, 32, .60, .10, .20),
  _Leaf(-.04, -.02, 52, .48, .09, .16),
  _Leaf(-.04, -.02, 84, .28, .07, .24),
  _Leaf(-.04, -.02, 62, .36, .08, .28),
  // Bottom right, fanning up and to the left.
  _Leaf(1.04, 1.02, 232, .46, .085, .12),
  _Leaf(1.04, 1.02, 262, .40, .08, .14),
  _Leaf(1.04, 1.02, 246, .54, .10, .20),
  _Leaf(1.04, 1.02, 224, .36, .08, .26),
  _Leaf(1.04, 1.02, 270, .26, .07, .24),
  // Bottom left, a smaller cluster.
  _Leaf(-.03, 1.01, 322, .30, .07, .14),
  _Leaf(-.03, 1.01, 298, .26, .065, .22),
  _Leaf(-.03, 1.01, 280, .20, .06, .16),
];

class _LeafPainter extends CustomPainter {
  const _LeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    for (final leaf in _leaves) {
      final length = leaf.length * w;
      final width = leaf.width * w;

      canvas.save();
      canvas.translate(leaf.anchorX * w, leaf.anchorY * size.height);
      canvas.rotate(leaf.angle * math.pi / 180);

      final body = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * .35, -width, length, 0)
        ..quadraticBezierTo(length * .35, width, 0, 0);
      canvas.drawPath(
        body,
        Paint()..color = AppColors.forest.withValues(alpha: leaf.alpha),
      );

      // Midrib and a few veins, in the base colour so they read as light lines.
      final vein = Paint()
        ..color = AppColors.base.withValues(alpha: .55)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(.8, w * .0028);
      canvas.drawLine(Offset(length * .04, 0), Offset(length * .9, 0), vein);
      for (final f in const [.3, .5, .7]) {
        final x = length * f;
        final reach = width * .55 * (1 - (f - .3) * .8);
        canvas.drawLine(Offset(x, 0), Offset(x + reach * .9, -reach), vein);
        canvas.drawLine(Offset(x, 0), Offset(x + reach * .9, reach), vein);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
