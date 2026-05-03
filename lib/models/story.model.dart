import 'dart:convert';

class PlanetStory {
  final String id;
  final String planetName;
  final String planetType;
  final String storyContent;
  final String artistName;
  final String artistPersona; // Detailed character description
  final String artistAccent; // Voice tune description for elevanlabs
  final String threshold; // The meaning of "Heaven's Door" in that universe
  final String songTitle; // Generated music title
  final String lyrics; //Generated music lyrics
  final String imagePrompt; //Key words to image generation
  final String sunoStyle; // Music style

  // URL'ler (Backend/Blob Storage)
  final String planetImageUrl;
  final String warSceneUrl;
  final String narratorVoiceUrl;
  final String sunoMusicUrl;
  final String newMusicUrl;
  final String planetArtistImageUrl;

  PlanetStory({
    required this.id,
    required this.planetName,
    required this.planetType,
    required this.storyContent,
    required this.artistName,
    required this.artistPersona,
    required this.artistAccent,
    required this.threshold,
    required this.songTitle,
    required this.lyrics,
    required this.imagePrompt,
    required this.sunoStyle,
    required this.planetImageUrl,
    required this.warSceneUrl,
    required this.narratorVoiceUrl,

    required this.sunoMusicUrl,
    required this.newMusicUrl,
    required this.planetArtistImageUrl,
  });

  factory PlanetStory.fromMap(Map<String, dynamic> map) {
    return PlanetStory(
      id: map['id'] ?? '',
      planetName: map['planet_name'] ?? '',
      planetType: map['planet_type'] ?? '',
      storyContent: map['story_content'] ?? '',
      artistName: map['artist_name'] ?? '',
      artistPersona: map['artist_persona'] ?? '',
      artistAccent: map['artist_accent'] ?? '',
      threshold: map['threshold'] ?? '',
      songTitle: map['song_title'] ?? 'Cosmic Resonance', // Fallback for old data
      lyrics: map['lyrics'] ?? '',
      imagePrompt: map['image_prompt'] ?? '',
      sunoStyle: map['suno_style'] ?? '',
      planetImageUrl: map['planet_image_url'] ?? '',
      warSceneUrl: map['war_scene_url'] ?? '',
      narratorVoiceUrl: map['narrator_voice_url'] ?? '',
      sunoMusicUrl: map['suno_music_url'] ?? '',
      newMusicUrl: map['new_music_url'] ?? '',
      planetArtistImageUrl: map['planet_artist_image_url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planet_name': planetName,
      'planet_type': planetType,
      'story_content': storyContent,
      'artist_name': artistName,
      'artist_persona': artistPersona,
      'artist_accent': artistAccent,
      'threshold': threshold,
      'song_title': songTitle,
      'lyrics': lyrics,
      'image_prompt': imagePrompt,
      'suno_style': sunoStyle,
      'planet_image_url': planetImageUrl,
      'war_scene_url': warSceneUrl,
      'narrator_voice_url': narratorVoiceUrl,
      'suno_music_url': sunoMusicUrl,
      'new_music_url': newMusicUrl,
      'planet_artist_image_url': planetArtistImageUrl,
    };
  }

  factory PlanetStory.fromJson(String source) =>
      PlanetStory.fromMap(json.decode(source) as Map<String, dynamic>);

  String toJson() => json.encode(toMap());
}
