import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../configs/app_colors.dart';
import '../../configs/app_constants.dart';

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key});

  /// Files inside htdocs\jmanz\uploads. To add your own photos (landscape,
  /// about 1600 x 900), copy them into that folder and add the names here.
  static const List<String> images = [
    'wedding_package.jpg',
    'nyama_choma.jpg',
    'biryani.jpg',
    'cake.jpg',
  ];

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % HeroCarousel.images.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _fallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.orange, Color(0xFFF59E0B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: HeroCarousel.images.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) => CachedNetworkImage(
            imageUrl:
                '${AppConstants.baseUrl}/uploads/${HeroCarousel.images[i]}',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            placeholder: (_, _) => _fallback(),
            errorWidget: (_, _, _) => _fallback(),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < HeroCarousel.images.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _page ? Colors.white : Colors.white54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
