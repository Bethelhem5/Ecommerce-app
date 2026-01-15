import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final String? Function(String?)? validator;
  final Color? labelColor;
  final Color? textColor;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.validator,
    this.labelColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      style: textColor != null ? TextStyle(color: textColor) : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: labelColor != null ? TextStyle(color: labelColor) : null,
      ),
    );
  }
}
