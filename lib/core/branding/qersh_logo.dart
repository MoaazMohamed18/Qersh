import 'package:flutter/material.dart';

/// شعار قرش (مربع أخضر بحواف دايرية وعملة ذهبية عليها حرف «ق»).
/// بيتستخدم في الشاشة الرئيسية.
class QershLogo extends StatelessWidget {
  const QershLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.227);
    return Semantics(
      label: 'شعار قرش',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF176B55).withAlpha(71),
              blurRadius: size * 0.22,
              offset: Offset(0, size * 0.08),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Image.asset(
            'assets/images/qersh_logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
