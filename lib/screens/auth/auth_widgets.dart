import 'package:flutter/material.dart';

import '../../theme.dart';

/// Hiasan gelombang biru-oranye di sudut seperti pada desain.
class SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()..color = AppColors.blue;
    final navy = Paint()..color = AppColors.navy;
    final orange = Paint()..color = AppColors.orange;

    final p1 = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.55, 0)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.04, 0, size.height * 0.14)
      ..close();
    canvas.drawPath(p1, navy);

    final p2 = Path()
      ..moveTo(0, size.height * 0.10)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.05, size.width * 0.62, 0)
      ..lineTo(size.width * 0.74, 0)
      ..quadraticBezierTo(size.width * 0.30, size.height * 0.08, 0, size.height * 0.17)
      ..close();
    canvas.drawPath(p2, orange);

    final p3 = Path()
      ..moveTo(size.width * 0.74, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.05)
      ..quadraticBezierTo(size.width * 0.9, size.height * 0.02, size.width * 0.74, 0)
      ..close();
    canvas.drawPath(p3, blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AuthBackground extends StatelessWidget {
  final Widget child;
  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: SwooshPainter())),
        SafeArea(child: child),
      ]),
    );
  }
}

class RoleChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const RoleChip({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: AppColors.blue),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      );
}
