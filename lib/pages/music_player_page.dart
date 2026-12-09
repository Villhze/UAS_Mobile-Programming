import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/like_manager.dart';
import '../models/player_manager.dart';
import '../models/playlist_manager.dart';
import '../models/song_model.dart';
import '../services/lyrics_api.dart';
import '../widget/song_card.dart';
import 'playlist_page.dart';

class MusicPlayerPage extends StatefulWidget {
  final Song song;
  final List<Song>? playlist;
  final int? index;
  const MusicPlayerPage({
    super.key,
    required this.song,
    this.playlist,
    this.index,
  });

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final queue = widget.playlist ?? [widget.song];
      final startIndex = widget.index ?? 0;
      context.read<PlayerManager>().playQueue(queue, startIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerManager>();
    final likes = context.watch<LikeManager>();
    final playlists = context.watch<PlaylistManager>();

    final song = player.currentSong ?? widget.song;
    final isLiked = likes.isLiked(song);
    final added = playlists.containsSong(song);

    final totalDuration = player.duration;
    final maxMs = totalDuration.inMilliseconds.toDouble();
    final posMs = player.position.inMilliseconds
        .clamp(0, maxMs > 0 ? maxMs.toInt() : 0)
        .toDouble();

    final screenWidth = MediaQuery.of(context).size.width;
    final coverSize = (screenWidth - 72).clamp(240.0, 320.0);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1A1B),
      body: Stack(
        children: [
          // Background Immersive Artwork with Blur & Gradient (Figma Style)
          if (song.artworkUrl.isNotEmpty)
            Positioned.fill(
              child: Opacity(
                opacity: 0.35,
                child: Image.network(
                  song.artworkUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x990A1213),
                      Color(0xE60F1A1B),
                      Color(0xFF0F1A1B),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Scrollable Content
          SafeArea(
            child: Column(
              children: [
                // Top Header (Centered Song Title without Back & Like buttons)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Center(
                    child: Text(
                      song.trackName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.36,
                      ),
                    ),
                  ),
                ),

                // Scrollable Body: Player Card + Lyrics Section
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),

                        // Album Cover Art (1:1 Ratio with rounded 18 & Shadow)
                        Container(
                          width: coverSize,
                          height: coverSize,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.45),
                                blurRadius: 28,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: CoverArt(
                              song.artworkUrl,
                              size: coverSize,
                              radius: 18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Bottom Player Card (Figma Glassmorphism Panel)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 22),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.12),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              // Song Title
                              Text(
                                song.trackName,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: -0.48,
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Artist & Album
                              Text(
                                song.artistName,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF93989D),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Slider Progress Bar
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4,
                                  thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6),
                                  activeTrackColor: const Color(0xFF4B8E96),
                                  inactiveTrackColor: Colors.white24,
                                  thumbColor: Colors.white,
                                  overlayColor:
                                      const Color(0xFF4B8E96).withOpacity(0.2),
                                ),
                                child: Slider(
                                  value: posMs,
                                  max: maxMs > 0 ? maxMs : 1,
                                  onChangeStart: maxMs > 0
                                      ? (_) => player.beginSeek()
                                      : null,
                                  onChanged: maxMs > 0
                                      ? (v) => player.updateSeekPreview(
                                            Duration(milliseconds: v.toInt()),
                                          )
                                      : null,
                                  onChangeEnd: maxMs > 0
                                      ? (v) => player.commitSeek(
                                            Duration(milliseconds: v.toInt()),
                                          )
                                      : null,
                                ),
                              ),

                              // Duration Labels
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      Song.formatTime(player.position),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF93989D),
                                      ),
                                    ),
                                    Text(
                                      Song.formatTime(totalDuration),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF93989D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Error Message (if any)
                              if (player.error != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    player.error!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFFFF8A80),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),

                              // Audio Controls Row (Figma Style)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Heart Favorite
                                  IconButton(
                                    tooltip: 'Favorit',
                                    iconSize: 24,
                                    icon: Icon(
                                      isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isLiked
                                          ? const Color(0xFFE53935)
                                          : Colors.white,
                                    ),
                                    onPressed: () => likes.toggleLike(song),
                                  ),

                                  // Skip Previous
                                  IconButton(
                                    tooltip: 'Sebelumnya',
                                    iconSize: 32,
                                    icon: const Icon(
                                      Icons.skip_previous_rounded,
                                      color: Colors.white,
                                    ),
                                    onPressed: player.hasPrevious
                                        ? player.previous
                                        : null,
                                  ),

                                  // Play / Pause Prominent Circular Button (Figma)
                                  Container(
                                    width: 62,
                                    height: 62,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.25),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      tooltip:
                                          player.isPlaying ? 'Jeda' : 'Putar',
                                      iconSize: 32,
                                      icon: Icon(
                                        player.isBuffering
                                            ? Icons.hourglass_top_rounded
                                            : player.isPlaying
                                                ? Icons.pause_rounded
                                                : Icons.play_arrow_rounded,
                                        color: const Color(0xFF112022),
                                      ),
                                      onPressed: player.togglePlayPause,
                                    ),
                                  ),

                                  // Skip Next
                                  IconButton(
                                    tooltip: 'Berikutnya',
                                    iconSize: 32,
                                    icon: const Icon(
                                      Icons.skip_next_rounded,
                                      color: Colors.white,
                                    ),
                                    onPressed:
                                        player.hasNext ? player.next : null,
                                  ),

                                  // Add to Playlist
                                  IconButton(
                                    tooltip: 'Simpan ke playlist',
                                    iconSize: 24,
                                    icon: Icon(
                                      added
                                          ? Icons.playlist_add_check_rounded
                                          : Icons.playlist_add_rounded,
                                      color: added
                                          ? const Color(0xFF4B8E96)
                                          : Colors.white,
                                    ),
                                    onPressed: () =>
                                        showAddToPlaylistSheet(context, song),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Secondary Controls: Shuffle & Repeat
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: player.isShuffle
                                        ? 'Acak aktif'
                                        : 'Acak mati',
                                    iconSize: 20,
                                    icon: Icon(
                                      Icons.shuffle_rounded,
                                      color: player.isShuffle
                                          ? const Color(0xFF4B8E96)
                                          : Colors.white54,
                                    ),
                                    onPressed: player.toggleShuffle,
                                  ),
                                  const SizedBox(width: 28),
                                  IconButton(
                                    tooltip: player.repeatMode == RepeatMode.off
                                        ? 'Ulangi mati'
                                        : player.repeatMode == RepeatMode.all
                                            ? 'Ulangi semua'
                                            : 'Ulangi satu lagu',
                                    iconSize: 20,
                                    icon: Icon(
                                      player.repeatMode == RepeatMode.one
                                          ? Icons.repeat_one_rounded
                                          : Icons.repeat_rounded,
                                      color: player.repeatMode != RepeatMode.off
                                          ? const Color(0xFF4B8E96)
                                          : Colors.white54,
                                    ),
                                    onPressed: player.cycleRepeatMode,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Section Lirik di Bagian Bawah (User Request)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.lyrics_rounded,
                                        color: Color(0xFF4B8E96),
                                        size: 22,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Lirik Lagu',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    tooltip: 'Muat ulang lirik',
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                    onPressed: player.reloadLyrics,
                                  ),
                                ],
                              ),
                              const Divider(
                                color: Colors.white12,
                                height: 24,
                              ),
                              FutureBuilder<LyricsResult?>(
                                future: player.lyricsResult,
                                builder: (context, result) {
                                  if (player.lyricsResult == null ||
                                      result.connectionState !=
                                          ConnectionState.done) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 20),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Color(0xFF4B8E96)),
                                        ),
                                      ),
                                    );
                                  }
                                  if (result.hasError) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16),
                                        child: Column(
                                          children: [
                                            const Text(
                                              'Gagal memuat lirik untuk lagu ini.',
                                              style: TextStyle(
                                                  color: Colors.white70),
                                            ),
                                            const SizedBox(height: 8),
                                            TextButton.icon(
                                              onPressed: player.reloadLyrics,
                                              icon: const Icon(
                                                  Icons.refresh_rounded,
                                                  size: 16),
                                              label: const Text('Coba lagi'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                  final data = result.data;
                                  if (data == null ||
                                      data.plainText.trim().isEmpty) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 24),
                                      child: Center(
                                        child: Text(
                                          'Lirik belum tersedia untuk lagu ini.',
                                          style: TextStyle(
                                            color: Color(0xFF93989D),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  if (data.isSynced) {
                                    return _SyncedLyricsView(
                                      lines: data.syncedLines,
                                      position: player.position,
                                      onTapLine: (line) =>
                                          player.commitSeek(line.time),
                                    );
                                  }
                                  return SelectableText(
                                    data.plainText,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.8,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncedLyricsView extends StatelessWidget {
  final List<LyricLine> lines;
  final Duration position;
  final ValueChanged<LyricLine> onTapLine;

  const _SyncedLyricsView({
    required this.lines,
    required this.position,
    required this.onTapLine,
  });

  int _activeIndex() {
    int active = -1;
    for (int i = 0; i < lines.length; i++) {
      if (position >= lines[i].time) {
        active = i;
      } else {
        break;
      }
    }
    return active;
  }

  @override
  Widget build(BuildContext context) {
    final activeIdx = _activeIndex();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF4B8E96).withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'SYNCED · Ketuk baris untuk lompat',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF7FD1DA),
              letterSpacing: 0.4,
            ),
          ),
        ),
        for (int i = 0; i < lines.length; i++)
          InkWell(
            onTap: () => onTapLine(lines[i]),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: i == activeIdx
                    ? const Color(0xFF4B8E96).withValues(alpha: 0.22)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                lines[i].text,
                style: TextStyle(
                  fontSize: i == activeIdx ? 17 : 15,
                  height: 1.5,
                  fontWeight:
                      i == activeIdx ? FontWeight.w700 : FontWeight.w400,
                  color: i == activeIdx
                      ? Colors.white
                      : i < activeIdx
                          ? Colors.white54
                          : Colors.white70,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
