import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:festou/src/helpers/keys.dart';

OutlineInputBorder _fieldBorder(Color color, {double width = 1.0}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14.0),
    borderSide: BorderSide(color: color, width: width),
  );
}

Widget myRow({
  required String label,
  required TextEditingController controller,
  required String? Function(String?)? validator,
  Function(String)? onChanged,
  String? prefix,
  int? maxLines,
  bool enabled = true,
  bool alwaysOnTop = false,
  bool onlyNumber = false,
  List<TextInputFormatter>? inputFormatters,
}) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF6100FF).withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: TextFormField(
      key: Keys.kTextFormField,
      keyboardType: onlyNumber ? TextInputType.number : null,
      onChanged: onChanged,
      validator: validator,
      textInputAction: TextInputAction.done,
      enabled: enabled,
      controller: controller,
      inputFormatters: inputFormatters,
      maxLines: maxLines, //
      cursorColor: const Color(0xFF6100FF),
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: enabled ? const Color(0xFF1C1426) : const Color(0xFF8A8096),
        overflow: TextOverflow.ellipsis,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFF3EEF9),
        floatingLabelBehavior:
            alwaysOnTop ? FloatingLabelBehavior.always : null,
        labelStyle: const TextStyle(
          fontFamily: 'Inter',
          color: Color(0xFF8A8096),
          fontSize: 14,
        ),
        floatingLabelStyle: const TextStyle(
          fontFamily: 'Inter',
          color: Color(0xFF6100FF),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14.0,
          horizontal: 16.0,
        ),
        prefixText: prefix,
        prefixStyle: const TextStyle(
          fontFamily: 'Inter',
          color: Color(0xFF6100FF),
        ),
        label: Text(label),
        border: _fieldBorder(const Color(0xFFE8DFF8)),
        disabledBorder: _fieldBorder(const Color(0xFFE8DFF8)),
        enabledBorder: _fieldBorder(const Color(0xFFE8DFF8)),
        focusedBorder: _fieldBorder(const Color(0xFF7C3AED), width: 1.5),
        errorBorder: _fieldBorder(const Color(0xFFE5484D)),
        focusedErrorBorder: _fieldBorder(const Color(0xFFE5484D), width: 1.5),
      ),
    ),
  );
}
