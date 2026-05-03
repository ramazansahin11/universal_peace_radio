import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:universal_peace_radio/core/constants.dart';
import 'package:universal_peace_radio/data/golden_planets_data.dart';
import 'package:universal_peace_radio/models/story.model.dart';
import 'package:universal_peace_radio/screens/story_screen.dart';
//import 'package:universal_peace_radio/services/api_service.dart';

class MusicPlayerScreen extends StatefulWidget {
  final PlanetStory planetStory;
  final List<PlanetStory> allPlanets;
  final int currentIndex;

  const MusicPlayerScreen({
    super.key,
    required this.planetStory,
    required this.allPlanets,
    required this.currentIndex,
  });

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  late AudioPlayer player;
  bool isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    player = AudioPlayer();

    player.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });

    player.onPositionChanged.listen((position) {
      if (mounted) setState(() => _position = position);
    });

    player.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          isPlaying = false;
          _position = Duration.zero;
        });
      }
    });

    _playMusic();
  }

  Future<void> _playMusic() async {
    try {
      final url = widget.planetStory.newMusicUrl;
      if (url.isEmpty) {
        print("No music URL available for this planet.");
        return;
      }
      final source = url.startsWith('http') ? UrlSource(url) : AssetSource(url);
      await player.setSource(source);
      await player.resume();
      setState(() => isPlaying = true);
    } catch (e) {
      print("Error playing music: $e");
    }
  }

  Future<void> _pauseMusic() async {
    await player.pause();
    setState(() => isPlaying = false);
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(spaceBackground),
            fit: BoxFit.fill,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              top: -40,
              child: IgnorePointer(child: Image.asset(radioLogo, height: 240)),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Artist Image
                  if (widget.planetStory.planetArtistImageUrl.isNotEmpty)
                    Container(
                      width: size.height * 0.4,
                      height: size.height * 0.4,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image:
                              widget.planetStory.planetArtistImageUrl
                                  .startsWith('http')
                              ? NetworkImage(
                                      widget.planetStory.planetArtistImageUrl,
                                    )
                                    as ImageProvider
                              : AssetImage(
                                  widget.planetStory.planetArtistImageUrl,
                                ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  const SizedBox(height: 30),
                  // Artist Name
                  Text(
                    '${widget.planetStory.artistName} - ${widget.planetStory.songTitle}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: Colors.greenAccent, blurRadius: 15),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),
                  // Music Controller
                  Container(
                    width: size.width * 0.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.greenAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Slider
                        Row(
                          children: [
                            Text(
                              _formatDuration(_position),
                              style: const TextStyle(color: Colors.white),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: Colors.greenAccent,
                                  inactiveTrackColor: Colors.grey,
                                  thumbColor: Colors.white,
                                  trackHeight: 4.0,
                                ),
                                child: Slider(
                                  min: 0,
                                  max: _duration.inSeconds.toDouble() > 0
                                      ? _duration.inSeconds.toDouble()
                                      : 1.0,
                                  value: _position.inSeconds.toDouble().clamp(
                                    0.0,
                                    _duration.inSeconds.toDouble() > 0
                                        ? _duration.inSeconds.toDouble()
                                        : 1.0,
                                  ),
                                  onChanged: (value) async {
                                    final position = Duration(
                                      seconds: value.toInt(),
                                    );
                                    await player.seek(position);
                                  },
                                ),
                              ),
                            ),
                            Text(
                              _formatDuration(_duration),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Play/Pause Button
                        IconButton(
                          iconSize: 64,
                          icon: Icon(
                            isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                            color: Colors.greenAccent,
                          ),
                          onPressed: () {
                            if (isPlaying) {
                              _pauseMusic();
                            } else {
                              _playMusic();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Yeni Gezegenler Keşfet Butonu
                  ElevatedButton.icon(
                    onPressed: () async {
                      await player.stop();

                      bool isNewGenerated = false;

                      // Eger su anki liste statik listeden geliyorsa, veritabanindan cekmek icin bastan baslat
                      if (widget.allPlanets == goldenPlanets) {
                        if (!mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const StoryScreen(fetchFromBackend: true),
                          ),
                          (route) => route.isFirst,
                        );
                        return;
                      }

                      // Eger DB'de sirada bekleyen gezegen varsa onu al, yoksa basa (0. index) don
                      int nextIndex;
                      if (widget.currentIndex + 1 < widget.allPlanets.length) {
                        nextIndex = widget.currentIndex + 1;
                      } else {
                        // Sona geldik, basa don (generation kapali)
                        nextIndex = 0;
                      }

                      if (!mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => StoryScreen(
                            fetchFromBackend: true,
                            initialPlanets: widget.allPlanets,
                            initialIndex: nextIndex,
                          ),
                        ),
                        (route) => route.isFirst,
                      );
                    },
                    icon: const Icon(Icons.explore),
                    label: const Text("Discover New Planets"),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
