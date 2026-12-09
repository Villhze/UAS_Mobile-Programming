import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auth_manager.dart';
import '../models/player_manager.dart';
import '../models/song_model.dart';
import '../services/ytmusic_api.dart';
import '../widget/catalog_results.dart';
import '../widget/song_card.dart';
import 'music_pages.dart';
import 'music_player_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Song>> popular = YtMusicApi.tracks();
  late Future<List<Album>> albums = popular.then(YtMusicApi.albumsFromSongs);

  static const List<Map<String, dynamic>> indonesianSingers = [
    {
      'name': 'Pamungkas',
      'image':
          'https://yt3.googleusercontent.com/taxtgIghV9GbhxPOJ2_Utqh8T72EEBcGynoNX2dw9z-sSurU2GIW7vEM06ZYHJLOtcIOXvQZTpkfoJc=w544-h544-p-l90-rj',
      'color': Color(0xFFD1E8E2),
    },
    {
      'name': 'Lyodra',
      'image':
          'https://yt3.googleusercontent.com/fX1X2u4D_p36NXWXqmOJneksx8UuAC4YaZGU4IKShOMX4NtaA3CCKyMoFDh4B3WHEIjL6fg7Z4zwb0s=w544-h544-p-l90-rj',
      'color': Color(0xFFFFDDE4),
    },
    {
      'name': 'NIKI',
      'image':
          'https://yt3.googleusercontent.com/gKAVVgmPq8rRVjGXzkiaSxnHjfBdOBbl3kf1Nz2cel7vobVD5yzSVPE-Xr4c3brFq2nZ9xbbloRbPg=w544-h544-p-l90-rj',
      'color': Color(0xFFE2DCF7),
    },
    {
      'name': 'Tulus',
      'image':
          'https://yt3.googleusercontent.com/h8P1jEIZLM8lkMxNA6Nbq98b43wcqllJSNmcZTCRPAB-F6rG_0Nqw5w7fwou0PN1QGwSW5viwWD5NV0=w544-h544-p-l90-rj',
      'color': Color(0xFFD8F3DC),
    },
    {
      'name': 'Mahalini',
      'image':
          'https://yt3.googleusercontent.com/VdgLqr3Sno_U1IXj9qzk43azloCsjBeDy6MpFjfD8kMmco0AeL81qow0cpHynDfpaVlujCY11O7QO4d6=w544-h544-p-l90-rj',
      'color': Color(0xFFFFE5D9),
    },
    {
      'name': 'Tiara Andini',
      'image':
          'https://lh3.googleusercontent.com/gYD0RV885nA7hEE9gMEZyiB-aqbiOugfsXaVChO4zBXtOqzKsiiVFGBZin01zDizrp_LeBELRrSuRw=w544-h544-p-l90-rj',
      'color': Color(0xFFD0F4DE),
    },
  ];

  final Map<String, Future<List<Song>>> _artistSongs = {};

  Future<List<Song>> _artistFuture(String artist) {
    return _artistSongs.putIfAbsent(
      artist,
      () => YtMusicApi.artistTracks(artist, limit: 6),
    );
  }

  void reload() {
    setState(() {
      popular = YtMusicApi.tracks();
      albums = popular.then(YtMusicApi.albumsFromSongs);
      _artistSongs.clear();
    });
  }

  Widget _buildHeadline(
    BuildContext context, {
    required String title,
    required VoidCallback onSeeAll,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF112022),
              letterSpacing: -0.4,
            ),
          ),
        ),
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(4),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              'See all',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4B8E96),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onRefresh() async {
    reload();
    try {
      await popular;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final recentlyPlayed = context.watch<PlayerManager>().recentlyPlayed;
    final auth = context.watch<AuthManager>();
    final favoriteArtists = auth.favoriteArtists;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: const Color(0xFF4B8E96),
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title & Greeting (Figma Header)
              Text(
                'Dimusic',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : const Color(0xFF93989D),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Selamat pagi, ${auth.firstName}!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF112022),
                  letterSpacing: -0.36,
                ),
              ),
              const SizedBox(height: 24),

              // Recently Played Section (muncul jika sudah memutar lagu)
              if (recentlyPlayed.isNotEmpty) ...[
                _buildHeadline(
                  context,
                  title: 'Baru Diputar',
                  onSeeAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MusicPage()),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recentlyPlayed.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final song = recentlyPlayed[index];
                      return Container(
                        width: 130,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MusicPlayerPage(
                                song: song,
                                playlist: List.of(recentlyPlayed),
                                index: index,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CoverArt(song.artworkUrl,
                                  width: 118, height: 86, radius: 8),
                              const SizedBox(height: 6),
                              Text(
                                song.trackName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF112022),
                                ),
                              ),
                              Text(
                                song.artistName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF93989D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Section 1: "Made for you"
              _buildHeadline(
                context,
                title: 'Made for you',
                onSeeAll: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MusicPage()),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 195,
                child: CatalogResults<Album>(
                  future: albums,
                  retry: reload,
                  content: (items) => ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final album = items[index];
                      return Container(
                        width: 190,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: cardColor,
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
                                builder: (_) => MusicPage(album: album),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CoverArt(
                                    album.artworkUrl,
                                    width: 182,
                                    height: 100,
                                    radius: 8,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    album.albumName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF112022),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    album.artistName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF93989D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Section 2: "Popular Indonesian Singers"
              _buildHeadline(
                context,
                title: 'Popular Indonesian Singers',
                onSeeAll: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MusicPage()),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: indonesianSingers.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final singer = indonesianSingers[index];
                    final name = singer['name'] as String;
                    final image = singer['image'] as String? ?? '';
                    final color = singer['color'] as Color;

                    return Container(
                      width: 104,
                      decoration: BoxDecoration(
                        color: cardColor,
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
                              builder: (_) => MusicPage(initialQuery: name),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipOval(
                                  child: image.isNotEmpty
                                      ? Image.network(
                                          image,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              CircleAvatar(
                                            radius: 25,
                                            backgroundColor: color,
                                            child: Text(
                                              name.substring(0, 1),
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF112022),
                                              ),
                                            ),
                                          ),
                                          loadingBuilder:
                                              (context, child, progress) {
                                            if (progress == null) return child;
                                            return CircleAvatar(
                                              radius: 25,
                                              backgroundColor: color,
                                              child: SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color:
                                                      const Color(0xFF4B8E96),
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : CircleAvatar(
                                          radius: 25,
                                          backgroundColor: color,
                                          child: Text(
                                            name.substring(0, 1),
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF112022),
                                            ),
                                          ),
                                        ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  name,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF112022),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),

              // Recommended Artists Collections (mengikuti selera artis pilihan akun)
              for (final artist in favoriteArtists) ...[
                _buildHeadline(
                  context,
                  title: '$artist Collection',
                  onSeeAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MusicPage(initialQuery: artist),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 175,
                  child: CatalogResults<Song>(
                    future: _artistFuture(artist),
                    retry: reload,
                    content: (songs) => ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: songs.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final song = songs[index];
                        return Container(
                          width: 160,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: cardColor,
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
                                padding: const EdgeInsets.all(4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CoverArt(
                                      song.artworkUrl,
                                      width: 152,
                                      height: 100,
                                      radius: 8,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      song.trackName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF112022),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      song.artistName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF93989D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
