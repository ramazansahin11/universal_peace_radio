import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late AudioPlayer player;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    player = AudioPlayer();
    // Sayfa açıldığında çalmayı dener, ancak tarayıcı büyük ihtimalle engelleyecektir.
    _playMusic();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> _playMusic() async {
    try {
      await player.setReleaseMode(.loop);
      await player.setSource(AssetSource("sounds/knocking.mp3"));
      await player.setVolume(0.5);
      await player.resume();
      setState(() => isPlaying = true);
      print(isPlaying);
    } catch (e) {
      print("Otomatik oynatma tarayıcı tarafından engellendi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/space.jpg"),
          fit: BoxFit.fill,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Background images first (at the bottom of the Stack)
            IgnorePointer(
              child: Stack(
                children: [
                  Positioned(
                    left: -30,
                    top: -40,
                    child: Image.asset('assets/images/upr.png', height: 240),
                  ),
                  Positioned(
                    bottom: -900,
                    right: 0,
                    left: 0,
                    child: Image.asset(
                      'assets/images/planet.jpg',
                      height: 1600,
                      width: 1000,
                    ),
                  ),
                ],
              ),
            ),

            // Lyrics background animation
            const IgnorePointer(child: LyricsPortal()),

            // Interactive elements last (at the top of the Stack)
            Center(
              child: GestureDetector(
                onTap: () {},
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Beyaz portal arka planı
                    Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withAlpha(150),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    Image.asset(
                      'assets/images/find_the_peace.png',
                      height: 480,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ),

            // if the music don't start automatically, play it with this button
            if (!isPlaying)
              Positioned(
                right: 30,
                top: 40,
                child: AnimatedBuilder(
                  animation: _controller.drive(
                    CurveTween(curve: Curves.easeInOut),
                  ),
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // if the button is visible, it will pulsate
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withAlpha(
                              ((0.5 - _controller.value / 2) * 255).toInt(),
                            ),
                          ),
                        ),
                        child!,
                      ],
                    );
                  },
                  child: IconButton(
                    onPressed: _playMusic,
                    icon: const Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LyricsPortal extends StatefulWidget {
  const LyricsPortal({super.key});

  @override
  State<LyricsPortal> createState() => _LyricsPortalState();
}

class _LyricsPortalState extends State<LyricsPortal>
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
      duration: const Duration(seconds: 60),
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
            if (progress < 0.2)
              opacity = progress * 5; // İlk %20'lik dilimde belirir
            if (progress > 0.7)
              opacity = (1.0 - progress) * 3.3; // Son %30'luk dilimde kaybolur
            opacity = opacity.clamp(0.0, 1.0);

            if (scale < 0.05) return const SizedBox.shrink();

            return Center(
              child: Transform(
                transform: Matrix4.identity()
                  ..translate(0.0, yOffset) // Y ekseninde hareket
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
