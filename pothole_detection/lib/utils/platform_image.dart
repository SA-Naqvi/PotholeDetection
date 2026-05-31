import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Cross-platform image from a file-system path or blob URL.
///
/// On web, image_picker returns blob: URLs — use Image.network.
/// On mobile/desktop, use Image.file.
Widget pathImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  final placeholder = Container(
    width: width,
    height: height,
    color: AppColors.bgTertiary,
    child: const Center(
      child: Icon(Icons.image_outlined, color: AppColors.textTertiary, size: 32),
    ),
  );

  if (kIsWeb) {
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, _, _) => placeholder,
  );
}

/// Returns true only on non-web platforms where the file actually exists.
bool fileExistsSync(String path) {
  if (kIsWeb) return false;
  try {
    return File(path).existsSync();
  } catch (_) {
    return false;
  }
}

/// Last segment of a path, works on both web (blob URLs) and native.
String pathBasename(String path) {
  if (kIsWeb) {
    // Blob URLs look like blob:http://localhost/uuid — return the uuid tail.
    final last = path.split('/').where((s) => s.isNotEmpty).last;
    return last.length > 20 ? '${last.substring(0, 20)}...' : last;
  }
  return path.split(Platform.pathSeparator).last;
}
