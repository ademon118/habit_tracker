import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import '../services/audio_service_ref.dart';
import '../services/music_api_service.dart';

/// Audio listener page: real songs from Audius API. Shows profile (cover),
/// song name, and singer name. When you leave the app, playback continues
/// in Control Center and Dynamic Island (iOS).
class AudioListenerPage extends StatefulWidget {
  const AudioListenerPage({super.key});

  @override
  State<AudioListenerPage> createState() => _AudioListenerPageState();
}

class _AudioListenerPageState extends State<AudioListenerPage> {
  List<MusicTrack> _tracks = [];
  bool _loading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadTracks();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!mounted) return;
    setState(() {}); // Rebuild so clear button and placeholder update
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      final q = _searchController.text.trim();
      if (q.isEmpty) {
        _loadTracks();
      } else {
        _search(q);
      }
    });
  }

  Future<void> _loadTracks() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await MusicApiService.getTracks(limit: 25);
      if (mounted) {
        setState(() {
          _tracks = list;
          _loading = false;
          if (list.isEmpty) _error = 'No tracks found';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Failed to load songs';
        });
      }
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      _loadTracks();
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await MusicApiService.search(query.trim(), limit: 25);
      if (mounted) {
        setState(() {
          _tracks = list;
          _loading = false;
          if (list.isEmpty) _error = 'No results for "$query"';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Search failed';
        });
      }
    }
  }

  Future<void> _playTrack(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    await audioHandler.customAction('setTracks', {
      'tracks': _tracks.map((t) => t.toMap()).toList(),
      'playIndex': index,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Listen',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Now playing card
            StreamBuilder<MediaItem?>(
              stream: audioHandler.mediaItem,
              builder: (context, mediaSnapshot) {
                return StreamBuilder<PlaybackState>(
                  stream: audioHandler.playbackState,
                  builder: (context, stateSnapshot) {
                    final item = mediaSnapshot.data;
                    final state = stateSnapshot.data;
                    final playing = state?.playing ?? false;
                    final position = state?.updatePosition ?? Duration.zero;
                    final duration = item?.duration ?? Duration.zero;
                    final loading = state?.processingState ==
                        AudioProcessingState.loading;
                    final error = state?.processingState ==
                        AudioProcessingState.error;
                    final trackCount = _tracks.length;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                if (item != null) ...[
                                  // Profile (cover) + title + artist
                                  if (item.artUri != null)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        item.artUri!.toString(),
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _placeholderArt(),
                                      ),
                                    )
                                  else
                                    _placeholderArt(),
                                  const SizedBox(height: 12),
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.artist ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade700,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 20),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor:
                                          const Color(0xFF43A047),
                                      thumbColor: const Color(0xFF43A047),
                                    ),
                                    child: Slider(
                                      value: position.inMilliseconds
                                          .clamp(0, duration.inMilliseconds > 0
                                              ? duration.inMilliseconds
                                              : 1)
                                          .toDouble(),
                                      max: duration.inMilliseconds > 0
                                          ? duration.inMilliseconds.toDouble()
                                          : 100.0,
                                      onChanged: duration.inMilliseconds > 0
                                          ? (v) {
                                              audioHandler.seek(
                                                Duration(
                                                    milliseconds: v.toInt()),
                                              );
                                            }
                                          : null,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatDuration(position),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      Text(
                                        _formatDuration(duration),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        onPressed: trackCount > 1
                                            ? () => audioHandler
                                                .skipToPrevious()
                                            : null,
                                        icon: Icon(
                                          Icons.skip_previous,
                                          size: 36,
                                          color: trackCount > 1
                                              ? const Color(0xFF43A047)
                                              : Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Material(
                                        color: const Color(0xFF43A047),
                                        shape: const CircleBorder(),
                                        child: InkWell(
                                          onTap: loading
                                              ? null
                                              : () {
                                                  if (playing) {
                                                    audioHandler.pause();
                                                  } else {
                                                    audioHandler.play();
                                                  }
                                                },
                                          customBorder: const CircleBorder(),
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: loading
                                                ? SizedBox(
                                                    width: 28,
                                                    height: 28,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                              Color>(Colors
                                                              .white),
                                                    ),
                                                  )
                                                : Icon(
                                                    playing
                                                        ? Icons.pause
                                                        : Icons.play_arrow,
                                                    color: Colors.white,
                                                    size: 36,
                                                  ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      IconButton(
                                        onPressed: trackCount > 1
                                            ? () => audioHandler.skipToNext()
                                            : null,
                                        icon: Icon(
                                          Icons.skip_next,
                                          size: 36,
                                          color: trackCount > 1
                                              ? const Color(0xFF43A047)
                                              : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (error)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        'Playback error. Try another track.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red.shade700,
                                        ),
                                      ),
                                    ),
                                ] else
                                  Column(
                                    children: [
                                      Icon(
                                        Icons.music_note,
                                        size: 48,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        _loading
                                            ? 'Loading songs...'
                                            : 'Tap a song below to start',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'When you leave the app, playback continues in Control Center and Dynamic Island.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            // Search box
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search song or artist...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey.shade600,
                    size: 22,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey.shade600, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            _loadTracks();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: const TextStyle(fontSize: 15),
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  final q = value.trim();
                  if (q.isEmpty) {
                    _loadTracks();
                  } else {
                    _search(q);
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            // Track list header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Songs',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  if (_tracks.isNotEmpty)
                    TextButton.icon(
                      onPressed: _loading ? null : _loadTracks,
                      icon: Icon(Icons.refresh, size: 18, color: Colors.grey.shade700),
                      label: Text(
                        'Refresh',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Track list
            Expanded(
              child: _loading && _tracks.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF43A047)))
                  : _error != null && _tracks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _error!,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: _loadTracks,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF43A047),
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _tracks.length,
                          itemBuilder: (context, index) {
                            final track = _tracks[index];
                            return StreamBuilder<PlaybackState>(
                              stream: audioHandler.playbackState,
                              builder: (context, idxSnapshot) {
                                final currentIndex =
                                    idxSnapshot.data?.queueIndex ?? -1;
                                final isCurrent = currentIndex == index;
                                return ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: track.coverUrl != null
                                        ? Image.network(
                                            track.coverUrl!,
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                _listTilePlaceholder(
                                                    isCurrent),
                                          )
                                        : _listTilePlaceholder(isCurrent),
                                  ),
                                  title: Text(
                                    track.title,
                                    style: TextStyle(
                                      fontWeight: isCurrent
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    track.artist,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: isCurrent
                                      ? Icon(
                                          Icons.equalizer,
                                          color: const Color(0xFF43A047),
                                          size: 22,
                                        )
                                      : const Icon(
                                          Icons.play_circle_outline,
                                          color: Color(0xFF43A047),
                                          size: 28,
                                        ),
                                  onTap: () => _playTrack(index),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderArt() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.music_note,
        size: 48,
        color: Colors.grey.shade500,
      ),
    );
  }

  Widget _listTilePlaceholder(bool isCurrent) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isCurrent
            ? const Color(0xFF43A047).withOpacity(0.2)
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.music_note,
        color: isCurrent
            ? const Color(0xFF43A047)
            : Colors.grey.shade600,
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
