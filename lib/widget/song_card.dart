import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/like_manager.dart';
import '../models/song_model.dart';
import '../pages/music_player_page.dart';

class CoverArt extends StatelessWidget {
  final String url;
  final double? size;
  final double? width;
  final double? height;
  final double radius;
  const CoverArt(
    this.url, {
    super.key,
    this.size,
    this.width,
    this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width ?? size ?? 52.0;
    final effectiveHeight = height ?? size ?? 52.0;
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(Icons.music_note_rounded, color: Colors.grey),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: effectiveWidth,
        height: effectiveHeight,
        child: url.isEmpty
            ? placeholder
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
              ),
      ),
    );
  }
}

class SongCard extends StatelessWidget {
  final List<Song> songs;
  final int index;
  final Widget? trailing;
  const SongCard({
    super.key,
    required this.songs,
    required this.index,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final song = songs[index];
    final likes = context.watch<LikeManager>();
    final isLiked = likes.isLiked(song);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MusicPlayerPage(
                song: song,
                playlist: List.of(songs),
                index: index,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                CoverArt(
                  song.artworkUrl,
                  width: 100,
                  height: 78,
                  radius: 8,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        song.trackName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF112022),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        song.artistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF93989D),
                        ),
                      ),
                      if (song.albumName.isNotEmpty &&
                          song.albumName != song.trackName) ...[
                        const SizedBox(height: 2),
                        Text(
                          song.albumName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB0B4B8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                trailing ??
                    IconButton(
                      tooltip: 'Favorit',
                      iconSize: 22,
                      icon: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked
                            ? const Color(0xFFE53935)
                            : (isDark ? Colors.white70 : const Color(0xFF93989D)),
                      ),
                      onPressed: () => likes.toggleLike(song),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
