import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_strings.dart';
import '../../core/network/api_client.dart';

String formatDateTimeReadable(String value) {
  try {
    return DateFormat('dd.MM.yyyy HH:mm')
        .format(DateTime.parse(value).toLocal());
  } catch (_) {
    return value;
  }
}

String formatDateForApi(DateTime value) =>
    DateFormat('yyyy-MM-dd').format(value);

String? resolveApiFileUrl(String? value) {
  if (value == null || value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme) return uri.toString();
  return Uri.parse(ApiClient.baseUrlValue).resolve(value).toString();
}

class PortfolioThumbnail extends StatelessWidget {
  const PortfolioThumbnail({
    super.key,
    required this.imageUrl,
    this.width,
    this.height = 120,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  final String? imageUrl;
  final double? width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveApiFileUrl(imageUrl);
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: resolvedUrl == null
            ? _ImagePlaceholder(
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.image_not_supported_outlined),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final cacheWidth = _resolveCacheWidth(
                    context,
                    width: constraints.maxWidth.isFinite ? constraints.maxWidth : width,
                  );
                  return _NetworkImageWithFrame(
                    imageUrl: resolvedUrl,
                    width: width,
                    height: height,
                    fit: BoxFit.cover,
                    cacheWidth: cacheWidth,
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    errorIcon: Icons.broken_image_outlined,
                  );
                },
              ),
      ),
    );
  }
}

class _NetworkImageWithFrame extends StatelessWidget {
  const _NetworkImageWithFrame({
    required this.imageUrl,
    required this.fit,
    required this.backgroundColor,
    required this.errorIcon,
    this.width,
    this.height,
    this.cacheWidth,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int? cacheWidth;
  final Color backgroundColor;
  final IconData errorIcon;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return child;
        }
        return _ImagePlaceholder(
          backgroundColor: backgroundColor,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, __, ___) => _ImagePlaceholder(
        backgroundColor: backgroundColor,
        child: Icon(errorIcon),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({
    required this.backgroundColor,
    required this.child,
  });

  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor,
      child: Center(child: child),
    );
  }
}

int? _resolveCacheWidth(BuildContext context, {double? width}) {
  if (width == null || !width.isFinite || width <= 0) return null;
  final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  return (width * devicePixelRatio).round();
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class AccentPanel extends StatelessWidget {
  const AccentPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF2E7), Color(0xFFF4D8C7)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class LoadingBox extends StatelessWidget {
  const LoadingBox({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class MessageBanner extends StatelessWidget {
  const MessageBanner({super.key, this.error, this.info});

  final String? error;
  final String? info;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = error ?? info;
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    final color = error != null
        ? Theme.of(context).colorScheme.errorContainer
        : const Color(0xFFF0E4D6);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Text(strings.localizeMessage(text)),
    );
  }
}
