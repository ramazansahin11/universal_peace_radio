import 'dart:math' as math;

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:universal_peace_radio/core/constants.dart';
import 'package:universal_peace_radio/data/golden_planets_data.dart';
import 'package:universal_peace_radio/models/story.model.dart';
import 'package:universal_peace_radio/screens/music_player_screen.dart';
import 'package:universal_peace_radio/services/api_service.dart';

class StoryScreen extends StatefulWidget {
  final bool fetchFromBackend;
  final List<PlanetStory>? initialPlanets;
  final int initialIndex;

  const StoryScreen({
    super.key,
    this.fetchFromBackend = false,
    this.initialPlanets,
    this.initialIndex = 0,
  });

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _planetController;

  // Planet animation phases:
  // 0.0 - 0.25 : fade + scale in at center
  // 0.25 - 0.55: hold at center
  // 0.55 - 1.0 : slide to edge
  late Animation<double> _planetOpacity;
  late Animation<double> _planetScale;
  late Animation<double> _planetOffsetX;
  late AudioPlayer player;
  bool isPlaying = false;
  late ScrollController _scrollController;
  Duration _totalDuration = Duration.zero;

  bool _showPlanetName = false;
  bool _showPlanetType = false;
  bool _showStoryContent = false;
  bool _showCenterImage = false;

  bool isLoading = true;
  late int index;

  void nextPlanet() {
    setState(() {
      index++;
    });
  }

  List<PlanetStory> staticPlanet = [];

  @override
  void initState() {
    super.initState();
    player = AudioPlayer();
    _scrollController = ScrollController();
    index = widget.initialIndex;

    if (widget.fetchFromBackend) {
      _fetchData();
    } else {
      staticPlanet = goldenPlanets;
      isLoading = false;
      _startSequence();
    }

    player.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _totalDuration = duration);
    });

    player.onPositionChanged.listen((position) {
      if (isPlaying &&
          _totalDuration.inMilliseconds > 0 &&
          _scrollController.hasClients) {
        final progress =
            position.inMilliseconds / _totalDuration.inMilliseconds;
        final maxScroll = _scrollController.position.maxScrollExtent;
        // Auto-scroll exactly proportionally to the audio
        _scrollController.jumpTo(progress * maxScroll);
      }
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Planet entrance animation: total 7 seconds
    _planetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 12000),
    );

    _planetOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 25, // 0 -> 1.75s
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: 30, // 1.75s -> 3.85s (hold)
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: 45, // slide phase, keep visible
      ),
    ]).animate(_planetController);

    _planetScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.3,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 25,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 75),
    ]).animate(_planetController);

    // offsetX: 0 = centered, 1 = fully slid to edge
    _planetOffsetX = TweenSequence<double>([
      TweenSequenceItem(
        tween: ConstantTween(0.0),
        weight: 55, // appear + hold
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 45, // slide to edge
      ),
    ]).animate(_planetController);

    _planetController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _planetController.dispose();
    _scrollController.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    if (widget.initialPlanets != null && widget.initialPlanets!.isNotEmpty) {
      if (mounted) {
        setState(() {
          staticPlanet = widget.initialPlanets!;
          isLoading = false;
        });
        _startSequence();
      }
      return;
    }

    try {
      final planets = await ApiService().getPlanets();
      if (planets.isNotEmpty) {
        if (mounted) {
          setState(() {
            staticPlanet = planets;
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            staticPlanet = goldenPlanets;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          staticPlanet = goldenPlanets;
          isLoading = false;
        });
      }
    }

    if (mounted) {
      _startSequence();
    }
  }

  Future<void> _startSequence() async {
    // 1. Planet starts fading in at 0s. Let's wait 1.75s for it to appear.
    await Future.delayed(const Duration(milliseconds: 1750));
    if (mounted) setState(() => _showPlanetName = true);

    // 2. Wait 2.0s for name to type out (now slower), then show type.
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) setState(() => _showPlanetType = true);

    // 3. Planet starts sliding at 3.85s, finishes at 7.0s.
    // Let's wait 4.5s (total 1.75+2.0+4.5 = 8.25s). Give it more time so it starts after planet stops.
    await Future.delayed(const Duration(milliseconds: 8000));
    if (mounted) {
      setState(() => _showStoryContent = true);
    }

    // 4. Show center image 2 seconds after story content
    await Future.delayed(const Duration(milliseconds: 4000));
    if (mounted) {
      setState(() => _showCenterImage = true);
    }
  }

  Future<void> _playMusic() async {
    try {
      final url = staticPlanet[index].narratorVoiceUrl;
      final source = url.startsWith('http') ? UrlSource(url) : AssetSource(url);
      await player.setSource(source);
      await player.setVolume(0.2);

      await player.resume();
      setState(() => isPlaying = true);
    } catch (e) {
      print("Autoplay was blocked by the browser: $e");
    }
  }

  Future<void> _stopMusic() async {
    await player.stop();
    setState(() => isPlaying = false);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(color: Colors.greenAccent),
              SizedBox(height: 20),
              Text(
                "Searching cosmic frequencies...",
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(spaceBackground),
          fit: BoxFit.fill,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Background images first (at the bottom of the Stack)
            Stack(
              children: [
                Positioned(
                  left: -30,
                  top: -40,
                  child: IgnorePointer(
                    child: Image.asset(radioLogo, height: 240),
                  ),
                ),
                Positioned(
                  left: 100,
                  top: 200,
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    spacing: 12,
                    children: [
                      if (_showPlanetName)
                        Opacity(
                          opacity: 1,
                          child: DefaultTextStyle(
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.greenAccent,
                                  blurRadius: 15,
                                ),
                              ],
                            ),
                            child: AnimatedTextKit(
                              onNext: (p0, p1) => Duration(seconds: 1),
                              totalRepeatCount: 1,
                              pause: Duration(seconds: 2),
                              animatedTexts: [
                                TypewriterAnimatedText(
                                  "Planet Name: ${staticPlanet[index].planetName}",
                                  speed: const Duration(milliseconds: 100),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (_showPlanetType)
                        Opacity(
                          opacity: 1,
                          child: DefaultTextStyle(
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.greenAccent,
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: AnimatedTextKit(
                              totalRepeatCount: 1,
                              pause: Duration(seconds: 2),
                              animatedTexts: [
                                TypewriterAnimatedText(
                                  "Planet Type: ${staticPlanet[index].planetType}",
                                  speed: const Duration(milliseconds: 100),
                                ),
                              ],
                            ),
                          ),
                        ),
                      SizedBox(height: 12),
                      if (_showStoryContent)
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1000),
                          builder: (context, value, child) {
                            return Opacity(opacity: value, child: child);
                          },
                          child: SizedBox(
                            width: size.width * 0.4,
                            height:
                                size.height *
                                0.65, // Increased height to slow down scroll
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              child: Text(
                                staticPlanet[index].storyContent,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.greenAccent,
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_showCenterImage)
                  Positioned(
                    left:
                        size.width * 0.4 +
                        180, // Start slightly to the right of where the text ends
                    right: 40,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 1500),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.scale(
                              scale: 0.8 + (0.2 * value),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: size.width * 0.3,
                            maxHeight: size.height * 0.45,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(100),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: staticPlanet[index].warSceneUrl.isNotEmpty
                              ? (staticPlanet[index].warSceneUrl.startsWith(
                                      'http',
                                    )
                                    ? Image.network(
                                        staticPlanet[index].warSceneUrl,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        staticPlanet[index].warSceneUrl,
                                        fit: BoxFit.cover,
                                      ))
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _planetController,
                    builder: (context, child) {
                      // edgeTranslateX = (screenWidth+1500)/2 - screenWidth/2 = 750 (fixed)
                      // This replicates original Positioned(left:0, right:-1500) offset
                      const double edgeTranslateX = 750.0;
                      final double translateX =
                          _planetOffsetX.value * edgeTranslateX;

                      return Opacity(
                        opacity: _planetOpacity.value,
                        child: Transform.scale(
                          scale: _planetScale.value,
                          child: Transform.translate(
                            offset: Offset(translateX, 0),
                            child: Center(
                              child: Transform.rotate(
                                angle: -math.pi * 5 / 6,
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: staticPlanet[index].planetImageUrl.isNotEmpty
                        ? (staticPlanet[index].planetImageUrl.startsWith('http')
                              ? Image.network(
                                  staticPlanet[index].planetImageUrl,
                                  height: 1600,
                                  width: 1000,
                                )
                              : Image.asset(
                                  staticPlanet[index].planetImageUrl,
                                  height: 1600,
                                  width: 1000,
                                ))
                        : const SizedBox(height: 1600, width: 1000),
                  ),
                ),
              ],
            ),

            // if the music don't start automatically, play it with this button
            if (staticPlanet[index].narratorVoiceUrl.isNotEmpty)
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
                        if (!isPlaying) ...[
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
                        ],
                        if (isPlaying) ...[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: .5),
                            ),
                          ),
                        ],

                        child!,
                      ],
                    );
                  },
                  child: IconButton(
                    onPressed: isPlaying ? _stopMusic : _playMusic,
                    icon: isPlaying
                        ? Icon(Icons.pause, color: Colors.white, size: 30)
                        : Icon(Icons.play_arrow, color: Colors.white, size: 30),
                  ),
                ),
              ),

            // Music Player Navigate Button
            if (_showStoryContent)
              Positioned(
                bottom: 40,
                right: 40,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1000),
                  builder: (context, value, child) {
                    return Opacity(opacity: value, child: child);
                  },
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (isPlaying) {
                        _stopMusic();
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MusicPlayerScreen(
                            planetStory: staticPlanet[index],
                            allPlanets: staticPlanet,
                            currentIndex: index,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.music_note),
                    label: const Text("Start Music"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.6),
                      foregroundColor: Colors.greenAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      side: BorderSide(
                        color: Colors.greenAccent.withValues(alpha: 0.5),
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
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
