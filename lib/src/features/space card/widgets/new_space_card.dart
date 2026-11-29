import 'dart:async';
import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/providers/application_providers.dart';
import 'package:festou/src/features/space%20card/widgets/new_card_info.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:lottie/lottie.dart';

class NewSpaceCard extends ConsumerStatefulWidget {
  final SpaceModel space;
  final bool isReview;
  final bool hasHeart;
  final bool smallOne;
  bool isLocadorFlow;
  final ValueChanged<bool>? onFavoriteChanged;
  NewSpaceCard({
    super.key,
    required this.space,
    required this.isReview,
    required this.hasHeart,
    this.isLocadorFlow = false,
    this.smallOne = false,
    this.onFavoriteChanged,
  });

  @override
  ConsumerState<NewSpaceCard> createState() => _NewSpaceCardState();
}

class _NewSpaceCardState extends ConsumerState<NewSpaceCard> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  bool showLottie = false;
  int _currentIndex = 0;

  Color _ratingColor(double averageRating) {
    if (averageRating >= 4) return const Color(0xFF22A06B);
    if (averageRating >= 2) return const Color(0xFFE67E22);
    return const Color(0xFFE5484D);
  }

  void _toggleFavorite() {
    final spaceRepository = ref.read(spaceFirestoreRepositoryProvider);
    setState(() {
      widget.space.isFavorited = !widget.space.isFavorited;
      if (widget.space.isFavorited) showLottie = true;
    });
    spaceRepository.toggleFavoriteSpace(
      widget.space.spaceId,
      widget.space.isFavorited,
    );
    widget.onFavoriteChanged?.call(widget.space.isFavorited);
  }

  @override
  Widget build(BuildContext context) {
    final space = widget.space;
    final rating = double.tryParse(space.averageRating) ?? 0;
    final images = space.imagesUrl;
    final x = MediaQuery.of(context).size.width;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          UserService().updateLastSeen(space.spaceId);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewCardInfo(
                spaceId: space.spaceId,
                isLocadorFlow: widget.isLocadorFlow,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6100FF).withOpacity(0.07),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: Stack(
                  children: [
                    if (images.isEmpty)
                      AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Container(
                          color: const Color(0xFFF3EBFF),
                          child: const Center(
                            child: Icon(
                              Icons.image_outlined,
                              color: _accent,
                              size: 36,
                            ),
                          ),
                        ),
                      )
                    else
                      CarouselSlider(
                        items: images.map((imagePath) {
                          if (widget.isReview) {
                            return Image.file(
                              File(imagePath),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            );
                          }
                          return Image.network(
                            imagePath,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFF3EBFF),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.broken_image_outlined,
                                color: _accent,
                              ),
                            ),
                          );
                        }).toList(),
                        options: CarouselOptions(
                          aspectRatio: 16 / 10,
                          viewportFraction: 1,
                          enableInfiniteScroll: images.length > 1,
                          autoPlay: images.length > 1,
                          onPageChanged: (index, reason) {
                            setState(() => _currentIndex = index);
                          },
                        ),
                      ),
                    if (images.length > 1)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(images.length, (index) {
                            final active = _currentIndex == index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: active ? 16 : 7,
                              height: 7,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: active
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.45),
                              ),
                            );
                          }),
                        ),
                      ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6100FF).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          'R\$ ${space.preco}/h',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (widget.hasHeart) ...[
                      if (showLottie)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Center(
                              child: Lottie.asset(
                                'lib/assets/animations/heartBeats.json',
                                repeat: false,
                                width: x * 0.45,
                                onLoaded: (composition) {
                                  Timer(const Duration(seconds: 2), () {
                                    if (mounted) {
                                      setState(() => showLottie = false);
                                    }
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _toggleFavorite,
                            borderRadius: BorderRadius.circular(14),
                            child: Ink(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Colors.white.withOpacity(0.92),
                                border: Border.all(
                                  color: const Color(0xFFE8DFF8),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                space.isFavorited
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_outline_rounded,
                                size: 20,
                                color: space.isFavorited
                                    ? const Color(0xFFFF4D6D)
                                    : _ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      capitalizeTitle(space.titulo),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: _muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            capitalizeTitle('${space.bairro}, ${space.cidade}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _ratingColor(rating),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${space.numComments})',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _muted,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3EBFF),
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: const Color(0xFFE0D0FF)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                size: 14,
                                color: _accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${space.numLikes}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1);
}

String capitalizeTitle(String title) {
  List<String> exceptions = ["da", "de", "di", "do", "du"];

  List<String> words = title.toLowerCase().split(' ');

  for (int i = 0; i < words.length; i++) {
    if (!exceptions.contains(words[i]) || i == 0) {
      words[i] = words[i].substring(0, 1).toUpperCase() + words[i].substring(1);
    }
  }

  return words.join(' ');
}
