import 'package:flutter/material.dart';

enum AuthButtonType { primary, secondary, otp }

class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = AuthButtonType.primary,
    this.isLoading = false,
    this.enabled = true,
  });

  final String text;
  final VoidCallback? onPressed;
  final AuthButtonType type;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // DU.BTN Atoms
    const double height = 48.0; // DU.BTN.H
    const double radius = 8.0; // DU.BTN.RAD
    const double fontSize = 15.0;
    const FontWeight fontWeight = FontWeight.w600;

    Color bgColor;
    Color textColor;
    BorderSide? border;
    List<BoxShadow>? shadow;

    switch (type) {
      case AuthButtonType.primary:
        bgColor = const Color(0xFFC64450); // DU.BTN.PRI.BG
        textColor = Colors.white;
        shadow = [
          const BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 20,
            color: Color(0x73C64450), // DU.BTN.PRI.SHD (45% opacity)
          )
        ];
        break;
      case AuthButtonType.secondary:
        bgColor = Colors.white; 
        textColor = const Color(0xFF2B333E);
        border = const BorderSide(color: Color(0xFFE2E8F0)); 
        break;
      case AuthButtonType.otp:
        bgColor = Colors.transparent; 
        textColor = const Color(0xFF247F70);
        break;
    }

    final bool isActionable = enabled && !isLoading;

    return Opacity(
      opacity: isActionable ? 1.0 : 0.6,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(radius),
          border: border != null ? Border.fromBorderSide(border) : null,
          boxShadow: shadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isActionable ? onPressed : null,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      text,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: fontWeight,
                        color: textColor,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
