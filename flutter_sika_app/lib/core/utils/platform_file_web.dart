import 'package:flutter/material.dart';

Widget buildFileImage(String path, { BoxFit fit = BoxFit.cover, double? width, double? height }) {
  return Image.network(
    path,
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (_, __, ___) => const Center(
      child: Icon(Icons.broken_image, size: 40, color: Color(0xFF94A3B8)),
    ),
  );
}
