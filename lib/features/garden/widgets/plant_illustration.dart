import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/garden_plant.dart';

/// Custom-painted botanical illustration for every plant stage and pot style.
/// Ensures each growth stage (`seed`, `sprout`, `seedling`, `growing`, `mature`, `bloom`)
/// and wilted state has a clearly distinct visual appearance.
class PlantIllustration extends StatelessWidget {
  const PlantIllustration({
    super.key,
    required this.speciesId,
    required this.stage,
    this.potItemId = 'pot_terracotta',
    this.isWilted = false,
    this.size = 72,
  });

  final String speciesId;
  final PlantGrowthStage stage;
  final String potItemId;
  final bool isWilted;
  final double size;

  @override
  Widget build(BuildContext context) {
    final species = PlantCatalog.findSpecies(speciesId);
    final pot = PlantCatalog.findItem(potItemId);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PlantPainter(
          stage: stage,
          bloomColor: Color(species?.primaryHex ?? 0xFFFFD54F),
          secondaryColor: Color(species?.secondaryHex ?? 0xFFFFF8E1),
          potColor: Color(pot?.primaryHex ?? 0xFFC66B44),
          isWilted: isWilted,
          isExotic: species?.category == PlantCategory.exotic,
          isVegetable: species?.category == PlantCategory.vegetable,
        ),
      ),
    );
  }
}

class _PlantPainter extends CustomPainter {
  _PlantPainter({
    required this.stage,
    required this.bloomColor,
    required this.secondaryColor,
    required this.potColor,
    required this.isWilted,
    required this.isExotic,
    required this.isVegetable,
  });

  final PlantGrowthStage stage;
  final Color bloomColor;
  final Color secondaryColor;
  final Color potColor;
  final bool isWilted;
  final bool isExotic;
  final bool isVegetable;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // 1. Pot at bottom
    final potTop = h * 0.66;
    final potBottom = h * 0.94;
    final potTopHalf = w * 0.25;
    final potBotHalf = w * 0.17;

    final potPath = Path()
      ..moveTo(cx - potTopHalf, potTop)
      ..lineTo(cx + potTopHalf, potTop)
      ..lineTo(cx + potBotHalf, potBottom)
      ..lineTo(cx - potBotHalf, potBottom)
      ..close();

    final potPaint = Paint()..color = potColor;
    canvas.drawPath(potPath, potPaint);

    // Pot rim
    final rimRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, potTop),
        width: potTopHalf * 2.2,
        height: h * 0.08,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      rimRect,
      Paint()..color = Color.lerp(potColor, Colors.white, 0.18)!,
    );

    // Soil mound
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, potTop - h * 0.01),
        width: potTopHalf * 1.75,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFF5D4037),
    );

    final leafColor = isWilted
        ? const Color(0xFF8D7B48)
        : const Color(0xFF2E9E5B);
    final leafLight = isWilted
        ? const Color(0xFFA89864)
        : const Color(0xFF5CE08B);
    final stemPaint = Paint()
      ..color = isWilted ? const Color(0xFF79683A) : const Color(0xFF1F7A44)
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 2. Stage-specific plant geometry
    switch (stage) {
      case PlantGrowthStage.seed:
        // Visible seed peeking out of soil
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, potTop - h * 0.045),
            width: w * 0.14,
            height: h * 0.10,
          ),
          Paint()..color = const Color(0xFFD7A86E),
        );
        break;

      case PlantGrowthStage.sprout:
        final stemTop = Offset(cx + (isWilted ? w * 0.06 : 0), potTop - h * 0.16);
        canvas.drawLine(Offset(cx, potTop - h * 0.02), stemTop, stemPaint);
        _drawLeaf(canvas, stemTop, -0.7, w * 0.13, leafLight);
        _drawLeaf(canvas, stemTop, 0.7, w * 0.13, leafColor);
        break;

      case PlantGrowthStage.seedling:
        final top = Offset(cx + (isWilted ? w * 0.08 : 0), potTop - h * 0.28);
        canvas.drawLine(Offset(cx, potTop - h * 0.02), top, stemPaint);
        _drawLeaf(
          canvas,
          Offset(cx, potTop - h * 0.15),
          -0.9,
          w * 0.17,
          leafColor,
        );
        _drawLeaf(
          canvas,
          Offset(cx, potTop - h * 0.17),
          0.9,
          w * 0.17,
          leafLight,
        );
        _drawLeaf(canvas, top, -0.5, w * 0.14, leafLight);
        _drawLeaf(canvas, top, 0.5, w * 0.14, leafColor);
        break;

      case PlantGrowthStage.growing:
        final bend = isWilted ? w * 0.12 : 0.0;
        final top = Offset(cx + bend, potTop - h * 0.39);
        final path = Path()
          ..moveTo(cx, potTop - h * 0.02)
          ..quadraticBezierTo(cx - w * 0.04, potTop - h * 0.22, top.dx, top.dy);
        canvas.drawPath(path, stemPaint);
        _drawLeaf(canvas, Offset(cx, potTop - h * 0.14), -1.0, w * 0.21, leafColor);
        _drawLeaf(canvas, Offset(cx, potTop - h * 0.18), 1.0, w * 0.21, leafLight);
        _drawLeaf(canvas, Offset(cx + bend * 0.5, potTop - h * 0.28), -0.8, w * 0.19, leafLight);
        _drawLeaf(canvas, Offset(cx + bend * 0.5, potTop - h * 0.30), 0.8, w * 0.19, leafColor);
        // Small closed bud
        canvas.drawCircle(
          top,
          w * 0.065,
          Paint()..color = isWilted ? const Color(0xFF9E8D59) : bloomColor,
        );
        break;

      case PlantGrowthStage.mature:
        final bend = isWilted ? w * 0.14 : 0.0;
        final top = Offset(cx + bend, potTop - h * 0.45);
        final path = Path()
          ..moveTo(cx, potTop - h * 0.02)
          ..quadraticBezierTo(cx + w * 0.05, potTop - h * 0.24, top.dx, top.dy);
        canvas.drawPath(path, stemPaint);
        _drawLeaf(canvas, Offset(cx, potTop - h * 0.13), -1.1, w * 0.24, leafColor);
        _drawLeaf(canvas, Offset(cx, potTop - h * 0.16), 1.1, w * 0.24, leafLight);
        _drawLeaf(canvas, Offset(cx + bend * 0.4, potTop - h * 0.27), -0.85, w * 0.22, leafLight);
        _drawLeaf(canvas, Offset(cx + bend * 0.4, potTop - h * 0.31), 0.85, w * 0.22, leafColor);
        // Large swelling buds
        canvas.drawCircle(
          top,
          w * 0.10,
          Paint()..color = isWilted ? const Color(0xFFA08C5B) : bloomColor,
        );
        canvas.drawCircle(
          Offset(top.dx - w * 0.11, top.dy + h * 0.08),
          w * 0.06,
          Paint()..color = secondaryColor,
        );
        break;

      case PlantGrowthStage.bloom:
        final bend = isWilted ? w * 0.14 : 0.0;
        final top = Offset(cx + bend, potTop - h * 0.47);
        final path = Path()
          ..moveTo(cx, potTop - h * 0.02)
          ..quadraticBezierTo(cx - w * 0.04, potTop - h * 0.25, top.dx, top.dy);
        canvas.drawPath(path, stemPaint);

        _drawLeaf(canvas, Offset(cx, potTop - h * 0.13), -1.1, w * 0.25, leafColor);
        _drawLeaf(canvas, Offset(cx, potTop - h * 0.16), 1.1, w * 0.25, leafLight);
        _drawLeaf(canvas, Offset(cx + bend * 0.4, potTop - h * 0.28), -0.85, w * 0.22, leafLight);
        _drawLeaf(canvas, Offset(cx + bend * 0.4, potTop - h * 0.30), 0.85, w * 0.22, leafColor);

        if (isVegetable) {
          // Lush fruits/vegetables hanging cleanly
          final fruitPaint = Paint()
            ..color = isWilted ? const Color(0xFF8C6B4A) : bloomColor;
          canvas.drawCircle(Offset(top.dx, top.dy), w * 0.12, fruitPaint);
          canvas.drawCircle(
            Offset(top.dx - w * 0.13, top.dy + h * 0.09),
            w * 0.09,
            fruitPaint,
          );
          canvas.drawCircle(
            Offset(top.dx + w * 0.13, top.dy + h * 0.10),
            w * 0.09,
            fruitPaint,
          );
        } else {
          // Multi-petal flower / sakura / lotus blossom
          final petalColor =
              isWilted ? const Color(0xFF9C8962) : bloomColor;
          final petalCount = isExotic ? 8 : 6;
          for (int i = 0; i < petalCount; i++) {
            final angle = (2 * math.pi / petalCount) * i;
            final px = top.dx + math.cos(angle) * w * 0.12;
            final py = top.dy + math.sin(angle) * w * 0.12;
            canvas.drawCircle(
              Offset(px, py),
              w * 0.085,
              Paint()..color = petalColor,
            );
          }
          canvas.drawCircle(
            top,
            w * 0.08,
            Paint()..color = isWilted ? const Color(0xFF705E3E) : secondaryColor,
          );
        }
        break;
    }
  }

  void _drawLeaf(
    Canvas canvas,
    Offset origin,
    double angle,
    double length,
    Color color,
  ) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);
    final rect = Rect.fromLTWH(-length * 0.25, -length, length * 0.5, length);
    canvas.drawOval(rect, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlantPainter oldDelegate) {
    return oldDelegate.stage != stage ||
        oldDelegate.bloomColor != bloomColor ||
        oldDelegate.potColor != potColor ||
        oldDelegate.isWilted != isWilted;
  }
}
