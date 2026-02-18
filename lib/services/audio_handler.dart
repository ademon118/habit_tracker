// Background audio handler. Uses only audio_service + just_audio (no Flutter)
// so it can run in the audio_service isolate and power lock screen / Dynamic Island.
// Tracks are set from the UI via customAction('setTracks', ...) using API data.

import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// A single track (from API or set via customAction). Has profile art, song name, singer.
class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.url,
    this.artUri,
  });
  final String id;
  final String title;
  final String artist;
  final String url;
  final Uri? artUri;

  static AudioTrack fromMap(Map<String, dynamic> m) {
    final art = m['artUri'] as String?;
    return AudioTrack(
      id: (m['id'] as String?) ?? '',
      title: (m['title'] as String?) ?? 'Unknown',
      artist: (m['artist'] as String?) ?? 'Unknown',
      url: (m['url'] as String?) ?? '',
      artUri: art != null && art.isNotEmpty ? Uri.tryParse(art) : null,
    );
  }
}

/// Audio handler used by [AudioService]. Runs in a background isolate.
/// When the app is in background and audio is playing, iOS shows this in
/// Control Center and Dynamic Island (Now Playing).
/// Tracks are set via customAction('setTracks', { 'tracks': List<Map>, 'playIndex': int? }).
class HabitTrackerAudioHandler extends BaseAudioHandler {
  HabitTrackerAudioHandler() {
    _player.playbackEventStream.map(_transformEvent).listen(playbackState.add);
    _player.positionStream.listen(_broadcastPosition);
    _player.durationStream.listen(_broadcastDuration);
  }

  final AudioPlayer _player = AudioPlayer();
  List<AudioTrack> _tracks = [];
  int _currentIndex = 0;

  AudioTrack? get _currentTrack {
    if (_tracks.isEmpty) return null;
    return _tracks[_currentIndex.clamp(0, _tracks.length - 1)];
  }

  void _broadcastPosition(Duration position) {
    playbackState.add(playbackState.value.copyWith(
      updatePosition: position,
    ));
  }

  void _broadcastDuration(Duration? duration) {
    final item = mediaItem.value;
    if (item != null && duration != null) {
      mediaItem.add(item.copyWith(duration: duration));
    }
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        if (_tracks.length > 1) MediaControl.skipToPrevious,
        MediaControl.pause,
        if (_tracks.length > 1) MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [1],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[event.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
    );
  }

  Future<void> _loadAndPlay(AudioTrack track) async {
    playbackState.add(playbackState.value.copyWith(
      controls: [
        if (_tracks.length > 1) MediaControl.skipToPrevious,
        MediaControl.pause,
        if (_tracks.length > 1) MediaControl.skipToNext,
        MediaControl.stop,
      ],
      processingState: AudioProcessingState.loading,
    ));
    mediaItem.add(MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      artUri: track.artUri,
      duration: null,
    ));
    try {
      await _player.setUrl(track.url);
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.ready,
        playing: true,
        queueIndex: _currentIndex,
      ));
      await _player.play();
    } catch (e) {
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.error,
      ));
    }
  }

  @override
  Future<dynamic> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'setTracks' && extras != null) {
      final list = extras['tracks'] as List<dynamic>?;
      if (list == null || list.isEmpty) return null;
      _tracks = list
          .map((e) => AudioTrack.fromMap(Map<String, dynamic>.from(e as Map)))
          .where((t) => t.url.isNotEmpty)
          .toList();
      if (_tracks.isEmpty) return null;
      queue.add(_tracks
          .map((t) => MediaItem(
                id: t.id,
                title: t.title,
                artist: t.artist,
                artUri: t.artUri,
              ))
          .toList());
      final playIndex = extras['playIndex'] as int?;
      if (playIndex != null && playIndex >= 0 && playIndex < _tracks.length) {
        _currentIndex = playIndex;
        await _loadAndPlay(_tracks[playIndex]);
      }
      return null;
    }
    return await super.customAction(name, extras);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    _currentIndex = index;
    await _loadAndPlay(_tracks[index]);
  }

  @override
  Future<void> play() async {
    if (mediaItem.value == null && _tracks.isNotEmpty) {
      await _loadAndPlay(_tracks[_currentIndex]);
      return;
    }
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.idle,
      playing: false,
    ));
    mediaItem.add(null);
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    if (_tracks.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _tracks.length;
    await _loadAndPlay(_tracks[_currentIndex]);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_tracks.isEmpty) return;
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    _currentIndex = (_currentIndex - 1 + _tracks.length) % _tracks.length;
    await _loadAndPlay(_tracks[_currentIndex]);
  }
}
