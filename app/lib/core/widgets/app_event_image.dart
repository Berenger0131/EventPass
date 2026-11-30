import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:event_pass/core/constants/app_constants.dart';

/// Renders event images seamlessly whether they are:
/// - Base64 Data URLs (e.g. uploaded directly from device gallery/storage)
/// - Standard HTTP/HTTPS URLs (e.g. Unsplash or CDN)
/// - Empty/invalid (displays clean branded placeholder)
class AppEventImage extends StatelessWidget {
  final String? imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;

  const AppEventImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final fallbackWidget = placeholder ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
          child: const Center(
            child: Icon(
              Icons.event_seat_rounded,
              size: 44,
              color: Color(0xFF6C63FF),
            ),
          ),
        );

    final cleanUrl = imageUrl?.trim() ?? '';
    if (cleanUrl.isEmpty) {
      return fallbackWidget;
    }

    // 1. Base64 Data URL (e.g. "data:image/jpeg;base64,....")
    if (cleanUrl.startsWith('data:image')) {
      try {
        final commaIndex = cleanUrl.indexOf(',');
        final base64Data = commaIndex != -1
            ? cleanUrl.substring(commaIndex + 1)
            : cleanUrl;
        final bytes = base64Decode(base64Data);
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => fallbackWidget,
        );
      } catch (_) {
        return fallbackWidget;
      }
    }

    // 2. Network URL, including API-relative upload paths
    var networkUrl = cleanUrl;
    if (networkUrl.startsWith('/')) {
      final apiBase = AppConstants.apiBaseUrl;
      const marker = '/api/v1';
      final origin = apiBase.endsWith(marker)
          ? apiBase.substring(0, apiBase.length - marker.length)
          : apiBase;
      networkUrl = '$origin$networkUrl';
    }
    return Image.network(
      networkUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallbackWidget,
    );
  }
}
