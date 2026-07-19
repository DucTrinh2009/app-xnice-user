import 'package:flutter/material.dart';

class AuthInputField extends StatefulWidget {
  const AuthInputField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.errorText,
    this.onChanged,
    this.suffixIcon,
    this.enabled = true,
  });

  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;
  final bool enabled;

  @override
  State<AuthInputField> createState() => _AuthInputFieldState();
}

class _AuthInputFieldState extends State<AuthInputField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasError = widget.errorText != null;
    
    // DU.INP Atoms
    const double borderRadius = 6.0; // DU.RAD.SM
    const double height = 48.0; // DU.INP.H
    const double horizontalPad = 14.0;
    
    Color borderColor = const Color(0xFFE2E8F0); // DU.INP.BD.C
    double borderWidth = 1.0; // DU.INP.BD.W
    List<BoxShadow>? glow;

    if (_isFocused) {
      borderColor = const Color(0xFF247F70); // DU.INP.FOC.BD.C
      borderWidth = 1.5; // DU.INP.FOC.BD.W
      glow = [
        const BoxShadow(
          color: Color(0x33247F70), // DU.INP.FOC.GLOW (0x33 = 20%)
          blurRadius: 2.0,
          spreadRadius: 1.0,
        )
      ];
    } else if (hasError) {
      borderColor = const Color(0xFFC64450); // DU.INP.ERR.BD.C
      borderWidth = 1.5;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13.5, // DU.INP.LAB.S
            fontWeight: FontWeight.w500, // DU.INP.LAB.W
            color: Color(0xFF2B333E), // DU.CLR.INK
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: widget.enabled ? Colors.white : const Color(0xFFF8FAFB),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: glow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: horizontalPad),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            onChanged: widget.onChanged,
            style: const TextStyle(
              fontSize: 15.0, // DU.INP.TXT.S
              color: Color(0xFF2B333E),
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: const TextStyle(
                color: Color(0x662B333E), // brand-ink-65 approx
                fontSize: 15.0,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              suffixIcon: widget.suffixIcon,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorText!,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFFC64450),
            ),
          ),
        ],
      ],
    );
  }
}
