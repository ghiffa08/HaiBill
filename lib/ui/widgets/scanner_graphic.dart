import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Ilustrasi vektor barcode + 4 siku viewfinder + garis laser merah-coral
/// persis seperti layar `SCAN ITEM` & `ADD ITEM TO EXPENSES` di UI Kit.
class BarcodeScannerGraphic extends StatelessWidget {
  final double width;
  final double height;
  final double laserPosition; // 0.0 .. 1.0

  const BarcodeScannerGraphic({
    super.key,
    this.width = 160,
    this.height = 110,
    this.laserPosition = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? Colors.white : AppColors.canvasDark;
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _BarcodeScannerPainter(
          barColor: barColor,
          accentColor: AppColors.budgetOverRed,
          laserPosition: laserPosition,
        ),
      ),
    );
  }
}

class _BarcodeScannerPainter extends CustomPainter {
  final Color barColor;
  final Color accentColor;
  final double laserPosition;

  const _BarcodeScannerPainter({
    required this.barColor,
    required this.accentColor,
    required this.laserPosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bracketPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    const corner = 12.0;
    const inset = 6.0;
    final l = inset;
    final t = inset;
    final r = size.width - inset;
    final b = size.height - inset;

    // 4 siku sudut viewfinder
    final corners = Path()
      // Kiri atas
      ..moveTo(l, t + corner)
      ..lineTo(l, t)
      ..lineTo(l + corner, t)
      // Kanan atas
      ..moveTo(r - corner, t)
      ..lineTo(r, t)
      ..lineTo(r, t + corner)
      // Kiri bawah
      ..moveTo(l, b - corner)
      ..lineTo(l, b)
      ..lineTo(l + corner, b)
      // Kanan bawah
      ..moveTo(r - corner, b)
      ..lineTo(r, b)
      ..lineTo(r, b - corner);
    canvas.drawPath(corners, bracketPaint);

    // Batang-batang vertikal barcode
    const pattern = <double>[3.5, 2.0, 5.0, 2.5, 2.0, 4.5, 3.0, 2.0, 5.5, 2.5, 3.5];
    final totalUnits = pattern.fold<double>(0, (s, v) => s + v) + (pattern.length - 1) * 4.2;
    final innerWidth = size.width * 0.58;
    final scale = innerWidth / totalUnits;
    var x = (size.width - innerWidth) / 2;
    final barTop = size.height * 0.22;
    final barBottom = size.height * 0.74;
    final dotTop = size.height * 0.79;
    final dotBottom = size.height * 0.84;

    final barPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    for (var i = 0; i < pattern.length; i++) {
      final w = (pattern[i] * scale).clamp(1.8, 6.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(x, barTop, x + w, barBottom), const Radius.circular(2)),
        barPaint,
      );
      if (i.isEven) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(x, dotTop, x + w, dotBottom), const Radius.circular(1.5)),
          barPaint,
        );
      }
      x += w + 4.2 * scale;
    }

    // Garis laser horizontal menyala
    final laserY = barTop + (barBottom - barTop) * laserPosition.clamp(0.08, 0.92);
    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.24)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final laserPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(size.width * 0.14, laserY), Offset(size.width * 0.86, laserY), glowPaint);
    canvas.drawLine(Offset(size.width * 0.14, laserY), Offset(size.width * 0.86, laserY), laserPaint);
  }

  @override
  bool shouldRepaint(covariant _BarcodeScannerPainter oldDelegate) =>
      oldDelegate.laserPosition != laserPosition ||
      oldDelegate.barColor != barColor ||
      oldDelegate.accentColor != accentColor;
}
