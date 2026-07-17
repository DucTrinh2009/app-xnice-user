import 'package:flutter/material.dart';

class XNiceBrandLogo extends StatelessWidget {
  const XNiceBrandLogo({
    super.key,
    this.height = 24,
    this.light = false,
    this.semanticLabel = 'xNice',
  });

  final double height;
  final bool light;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Text(
        'xNice',
        style: TextStyle(
          fontFamily:
              '"Segoe Script", "Brush Script MT", "Snell Roundhand", cursive',
          fontSize: height,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w700,
          height: 1,
          color: light ? Colors.white : const Color(0xFFD24D63),
          shadows:
              light
                  ? const [
                    Shadow(
                      color: Color(0x66000000),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ]
                  : const [
                    Shadow(
                      color: Color(0x22FFFFFF),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
        ),
      ),
    );
  }
}
