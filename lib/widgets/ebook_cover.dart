import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/ebook.dart';

class EbookCover extends StatelessWidget {
  final Ebook ebook;
  final double width;
  final double height;
  final double radius;

  const EbookCover({
    super.key,
    required this.ebook,
    this.width = 92,
    this.height = 130,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor =
        AppColors.coverPalettes[ebook.id % AppColors.coverPalettes.length];

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (ebook.coverUrl != null && ebook.coverUrl!.isNotEmpty)
              Image.network(
                ebook.coverUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _GeneratedCover(
                  ebook: ebook,
                  baseColor: baseColor,
                ),
              )
            else
              _GeneratedCover(ebook: ebook, baseColor: baseColor),
            if (ebook.hasDiscount)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '-${ebook.discountPercent}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            if (ebook.isOwned)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GeneratedCover extends StatelessWidget {
  final Ebook ebook;
  final Color baseColor;

  const _GeneratedCover({required this.ebook, required this.baseColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [baseColor, baseColor.withValues(alpha: 0.72)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxHeight < 70) {
            return const Center(
              child: Icon(
                Icons.auto_stories_rounded,
                color: Colors.white,
                size: 22,
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    color: Colors.white70,
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'IKAPI JABAR',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                ebook.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ebook.authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 9.5),
              ),
            ],
          );
        },
      ),
    );
  }
}
