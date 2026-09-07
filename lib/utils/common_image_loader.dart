import 'dart:convert';
import 'dart:typed_data';
import 'package:biz_homecare_technician/utils/AppPrefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CommonImageLoader extends StatelessWidget {
  final String imageSource;
  final double? height;
  final double? width;
  final BoxFit fit;
  final Color? color;
  final Widget? placeholder;
  final VoidCallback? onLoadCompleted;

  const CommonImageLoader({
    super.key,
    required this.imageSource,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.color,
    this.placeholder,
    this.onLoadCompleted,
  });

  Widget get _defaultPlaceholder {
    final splashLogoUrl = AppPrefs().splashLogoUrl;
    if (splashLogoUrl != null && splashLogoUrl.isNotEmpty && imageSource != splashLogoUrl) {
      return CommonImageLoader(
        imageSource: splashLogoUrl,
        height: height,
        width: width,
        fit: fit,
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget get _errorWidget {
    final splashLogoUrl = AppPrefs().splashLogoUrl;
    if (splashLogoUrl != null && splashLogoUrl.isNotEmpty && imageSource != splashLogoUrl) {
      return CommonImageLoader(
        imageSource: splashLogoUrl,
        height: height,
        width: width,
        fit: fit,
      );
    }
    return Icon(Icons.error,
        color: color ?? Colors.grey,
        size: width != null && height != null
            ? (width! < height! ? width! * 0.5 : height! * 0.5)
            : 24.0);
  }

  // Helper method to detect if the image source is a Base64 string
  bool get _isBase64Image {
    try {
      // Check if it starts with common Base64 image prefixes
      final validBase64Prefixes = [
        'data:image/png;base64,',
        'data:image/jpeg;base64,',
        'data:image/jpg;base64,',
        'data:image/gif;base64,',
        'data:image/webp;base64,',
        'data:image/svg+xml;base64,',
      ];
      
      bool startsWithValidPrefix = validBase64Prefixes.any((prefix) => 
          imageSource.toLowerCase().startsWith(prefix.toLowerCase()));
      
      if (startsWithValidPrefix) {
        return true;
      }
      
      // Also check for plain Base64 (without data URL prefix)
      // Base64 typically contains only characters: A-Z, a-z, 0-9, +, /, =
      final base64Regex = RegExp(r'^[A-Za-z0-9+/=]*$');
      return base64Regex.hasMatch(imageSource) && 
             imageSource.isNotEmpty && 
             imageSource.length % 4 == 0;
    } catch (e) {
      return false;
    }
  }

  // Helper method to clean Base64 string (remove data URL prefix if present)
  String get _cleanBase64String {
    final base64Prefixes = [
      'data:image/png;base64,',
      'data:image/jpeg;base64,',
      'data:image/jpg;base64,',
      'data:image/gif;base64,',
      'data:image/webp;base64,',
      'data:image/svg+xml;base64,',
    ];
    
    for (final prefix in base64Prefixes) {
      if (imageSource.toLowerCase().startsWith(prefix.toLowerCase())) {
        return imageSource.substring(prefix.length);
      }
    }
    
    return imageSource;
  }

  // Helper method to detect if Base64 is an SVG
  bool _isBase64Svg(String base64String) {
    try {
      final Uint8List bytes = base64Decode(base64String);
      final String decodedString = String.fromCharCodes(bytes);
      return decodedString.trim().startsWith('<svg') || decodedString.trim().startsWith('<?xml');
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Handle Base64 images first
    if (_isBase64Image) {
      try {
        final String cleanBase64 = _cleanBase64String;
        final Uint8List bytes = base64Decode(cleanBase64);
        
        // Check if it's an SVG in Base64
        if (_isBase64Svg(cleanBase64)) {
          return SvgPicture.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            colorFilter:
                color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
            placeholderBuilder: (BuildContext context) {
              if (onLoadCompleted != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) => onLoadCompleted!());
              }
              return placeholder ?? _defaultPlaceholder;
            },
          );
        } else {
          // Raster image in Base64 (PNG, JPG, etc.)
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            color: color,
            colorBlendMode: color != null ? BlendMode.srcIn : null,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (frame != null && onLoadCompleted != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) => onLoadCompleted!());
              }
              return child;
            },
            errorBuilder: (context, error, stackTrace) => _errorWidget,
          );
        }
      } catch (e) {
        // If Base64 decoding fails, show error widget
        return _errorWidget;
      }
    }

    // Handle regular image sources (network, assets, SVG files)
    final bool isNetworkImage =
        imageSource.startsWith('http://') || imageSource.startsWith('https://');
    final bool isSvg = imageSource.toLowerCase().endsWith('.svg');

    if (isSvg) {
      if (isNetworkImage) {
        return SvgPicture.network(
          imageSource,
          width: width,
          height: height,
          fit: fit,
          colorFilter:
              color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
          placeholderBuilder: (BuildContext context) {
            if (onLoadCompleted != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onLoadCompleted!());
            }
            return placeholder ?? _defaultPlaceholder;
          },
        );
      } else {
        // Asset SVG
        return SvgPicture.asset(
          imageSource,
          width: width,
          height: height,
          fit: fit,
          colorFilter:
              color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
          placeholderBuilder: (BuildContext context) {
            if (onLoadCompleted != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onLoadCompleted!());
            }
            return placeholder ?? _defaultPlaceholder;
          },
        );
      }
    } else {
      // Raster image (PNG, JPG, etc.)
      if (isNetworkImage) {
        return CachedNetworkImage(
          imageUrl: imageSource,
          width: width,
          height: height,
          fit: fit,
          color: color, // For tinting raster images
          colorBlendMode: color != null ? BlendMode.srcIn : null,
          imageBuilder: (context, imageProvider) {
            if (onLoadCompleted != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onLoadCompleted!());
            }
            return Image(
              image: imageProvider,
              width: width,
              height: height,
              fit: fit,
              color: color,
              colorBlendMode: color != null ? BlendMode.srcIn : null,
            );
          },
          placeholder: (context, url) => placeholder ?? _defaultPlaceholder,
          errorWidget: (context, url, error) => _errorWidget,
        );
      } else {
        // Asset Raster Image
        return Image.asset(
          imageSource,
          width: width,
          height: height,
          fit: fit,
          color: color, // For tinting raster images
          colorBlendMode: color != null ? BlendMode.srcIn : null,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (frame != null && onLoadCompleted != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onLoadCompleted!());
            }
            return child;
          },
          errorBuilder: (context, error, stackTrace) {
            // You might want to log the error or show a specific UI
            // For now, it shows the same generic error icon
            return _errorWidget;
          },
        );
      }
    }
  }
}
