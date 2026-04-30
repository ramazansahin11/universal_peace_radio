import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:universal_peace_radio/screens/story_screen.dart';
import 'package:universal_peace_radio/widgets/animated_lyrics.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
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
      await player.setVolume(0.75);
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
                      'assets/images/photos/planet.jpg',
                      height: 1600,
                      width: 1000,
                    ),
                  ),
                ],
              ),
            ),

            // Lyrics background animation
            const IgnorePointer(child: AnimatedLyrics()),

            // Interactive elements last (at the top of the Stack)
            Center(
              child: GestureDetector(
                onTap: () {
                  player.stop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => StoryScreen()),
                  );
                },
                child: Stack(
                  alignment: .center,
                  children: [
                    // Beyaz portal arka planı
                    Container(
                      width: 200,
                      height: 200,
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
                      height: 360,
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
