import 'dart:convert';

class PlanetStory {
  final String id;
  final String planetName;
  final String planetType;
  final String storyContent; // Gezegenin uzun, atmosferik hikayesi
  final String historicalContext; // 1973/Vietnam/Dylan felsefi bağı
  final String artistName; // Sos Blyan, Lol Glyan vb.
  final String artistPersona; // Karakterin detaylı tanımı
  final String artistAccent; // ElevenLabs için ses tonu tarifi
  final String threshold; // "Heaven's Door"un o evrendeki anlamı
  final String lyrics; // Uyarlanmış şarkı sözleri
  final String storyScript; // Seslendirme için hazırlanan anlatı metni
  final String imagePrompt; // Görsel üretimi için anahtar kelimeler
  final String sunoStyle; // Müzik tarzı

  // URL'ler (Backend/Blob Storage)
  final String planetImageUrl;
  final String narratorVoiceUrl;
  final String storyVoiceUrl;
  final String sunoMusicUrl;

  PlanetStory({
    required this.id,
    required this.planetName,
    required this.planetType,
    required this.storyContent,
    required this.historicalContext,
    required this.artistName,
    required this.artistPersona,
    required this.artistAccent,
    required this.threshold,
    required this.lyrics,
    required this.storyScript,
    required this.imagePrompt,
    required this.sunoStyle,
    required this.planetImageUrl,
    required this.narratorVoiceUrl,
    required this.storyVoiceUrl,

    required this.sunoMusicUrl,
  });

  factory PlanetStory.fromMap(Map<String, dynamic> map) {
    return PlanetStory(
      id: map['id'] ?? '',
      planetName: map['planet_name'] ?? '',
      planetType: map['planet_type'] ?? '',
      storyContent: map['story_content'] ?? '',
      historicalContext: map['historical_context'] ?? '',
      artistName: map['artist_name'] ?? '',
      artistPersona: map['artist_persona'] ?? '',
      artistAccent: map['artist_accent'] ?? '',
      threshold: map['threshold'] ?? '',
      lyrics: map['lyrics'] ?? '',
      storyScript: map['story_script'] ?? '',
      imagePrompt: map['image_prompt'] ?? '',
      sunoStyle: map['suno_style'] ?? '',
      planetImageUrl: map['planet_image_url'] ?? '',
      narratorVoiceUrl: map['narrator_voice_url'],
      storyVoiceUrl: map['story_voice_url'] ?? '',
      sunoMusicUrl: map['suno_music_url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planet_name': planetName,
      'planet_type': planetType,
      'story_content': storyContent,
      'historical_context': historicalContext,
      'artist_name': artistName,
      'artist_persona': artistPersona,
      'artist_accent': artistAccent,
      'threshold': threshold,
      'lyrics': lyrics,
      'story_script': storyScript,
      'image_prompt': imagePrompt,
      'suno_style': sunoStyle,
      'planet_image_url': planetImageUrl,
      'narrator_voice_url': narratorVoiceUrl,
      'story_voice_url': storyVoiceUrl,
      'suno_music_url': sunoMusicUrl,
    };
  }

  // JSON serileştirme/deserileştirme yardımcıları (gerekirse)
  factory PlanetStory.fromJson(String source) =>
      PlanetStory.fromMap(json.decode(source) as Map<String, dynamic>);

  String toJson() => json.encode(toMap());
}
