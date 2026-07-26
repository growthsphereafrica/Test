import 'dart:io';
import 'package:flutter/widgets.dart';

Widget buildFileImage(String path, { BoxFit fit = BoxFit.cover, double? width, double? height }) {
  return Image.file(
    File(path),
    fit: fit,
    width: width,
    height: height,
  );
}
