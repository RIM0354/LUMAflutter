import 'dart:convert';

import 'package:flutter/material.dart';

class ClothingImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ClothingImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return _placeholder();

    if (source.startsWith('data:image')) {
      try {
        final bytes = base64Decode(source.substring(source.indexOf(',') + 1));
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    return Image.network(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : SizedBox(
              width: width,
              height: height,
              child: const Center(child: CircularProgressIndicator()),
            ),
    );
  }

  Widget _placeholder() => Container(
    width: width,
    height: height,
    color: const Color(0xFFEDE8E0),
    child: const Icon(Icons.checkroom, color: Color(0xFF8A8580)),
  );
}
