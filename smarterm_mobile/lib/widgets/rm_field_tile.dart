import 'package:flutter/material.dart';

class RmFieldTile extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;
  final String? hint;
  final Color? labelColor;
  final IconData? icon;

  const RmFieldTile({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines   = 1,
    this.hint,
    this.labelColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = labelColor ?? const Color(0xFF1A56DB);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10)),
              border: Border(
                  bottom: BorderSide(
                      color: color.withValues(alpha: 0.15))),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 6),
                ],
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                        letterSpacing: 0.3)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextFormField(
              controller: controller,
              maxLines:   maxLines,
              style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF111827),
                  height: 1.5),
              decoration: InputDecoration(
                hintText:      hint ?? 'Belum terisi',
                hintStyle:     const TextStyle(
                    color: Color(0xFFD1D5DB), fontSize: 13),
                border:        InputBorder.none,
                isDense:       true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}