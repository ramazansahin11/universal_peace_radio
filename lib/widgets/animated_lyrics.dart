import 'package:flutter/material.dart';

class AnimatedLyrics extends StatefulWidget {
  const AnimatedLyrics({super.key});

  @override
  State<AnimatedLyrics> createState() => _AnimatedLyricsState();
}

class _AnimatedLyricsState extends State<AnimatedLyrics>
    with SingleTickerProviderStateMixin {
  late AnimationController _lyricsController;

  final List<String> _lyrics = [
    "Mama, take this badge off of me",
    "I can't use it anymore",
    "It's gettin' dark, too dark to see",
    "I feel I'm knockin' on heaven's door",
    "Knock, knock, knockin' on heaven's door",
    "Knock, knock, knockin' on heaven's door",
    "Knock, knock, knockin' on heaven's door",
    "Knock, knock, knockin' on heaven's door",
    "Mama, put my guns in the ground",
    "I can't shoot them anymore",
    "That long black cloud is comin' down",
    "I feel I'm knockin' on heaven's door",
  ];

  @override
  void initState() {
    super.initState();
    _lyricsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _lyricsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(_lyrics.length, (index) {
        final double start = index / _lyrics.length;
        return AnimatedBuilder(
          animation: _lyricsController,
          builder: (context, child) {
            double progress = (_lyricsController.value - start) % 1.0;
            if (progress < 0) progress += 1.0;

            final double yOffset =
                (0.6 - progress * 1.4) * MediaQuery.of(context).size.height / 2;

            final double scale = (1.2 - progress).clamp(0.0, 1.2);
            double opacity = 1.0;
            if (progress < 0.2) opacity = progress * 5;
            if (progress > 0.7) opacity = (1.0 - progress) * 3.3;
            opacity = opacity.clamp(0.0, 1.0);

            if (scale < 0.05) return const SizedBox.shrink();

            return Center(
              child: Transform(
                transform: Matrix4.identity()
                  ..translate(0.0, yOffset)
                  ..scale(scale),
                alignment: .center,
                child: Opacity(
                  opacity: opacity,
                  child: Text(
                    _lyrics[index],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: Colors.greenAccent, blurRadius: 15),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
