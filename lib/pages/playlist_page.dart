import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/like_manager.dart';
import '../models/player_manager.dart';
import '../models/playlist_manager.dart';
import '../models/song_model.dart';
import '../widget/song_card.dart';
import 'music_player_page.dart';

Future<void> showCreatePlaylistDialog(BuildContext context,
    {UserPlaylist? renameTarget}) async {
  final controller = TextEditingController(text: renameTarget?.name ?? '');
  final manager = context.read<PlaylistManager>();
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(renameTarget == null ? 'Buat Playlist Baru' : 'Ubah Nama'),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'Contoh: Lagu Galau, Santai Sore...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF4B8E96),
          ),
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: Text(renameTarget == null ? 'Buat' : 'Simpan'),
        ),
      ],
    ),
  );

  if (result != null && result.isNotEmpty) {
    if (renameTarget == null) {
      manager.createPlaylist(result);
    } else {
      manager.renamePlaylist(renameTarget.id, result);
    }
  }
}

Future<void> showAddToPlaylistSheet(BuildContext context, Song song) async {
  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Consumer<PlaylistManager>(
      builder: (context, manager, _) {
        final playlists = manager.playlists;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Simpan ke Playlist',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    TextButton.icon(
                      onPressed: () => showCreatePlaylistDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Buat Baru'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: playlists.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final p = playlists[index];
                      final added = manager.isSongInPlaylist(p.id, song);
                      return ListTile(
                        leading: _PlaylistMiniThumb(songs: p.songs, size: 44),
                        title: Text(p.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${p.songs.length} lagu'),
                        trailing: Icon(
                          added
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          color: added ? const Color(0xFF4B8E96) : Colors.grey,
                        ),
                        onTap: () {
                          if (added) {
                            manager.removeSongFromPlaylist(p.id, song);
                          } else {
                            manager.addSongToPlaylist(p.id, song);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class PlaylistPage extends StatefulWidget {
  const PlaylistPage({super.key});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  int _selectedTab = 0; // 0: Semua, 1: Playlist Saya, 2: Lagu Disukai
  String _filterQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<PlaylistManager>();
    final likes = context.watch<LikeManager>();
    final player = context.watch<PlayerManager>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF112022);

    final filteredPlaylists = manager.playlists.where((p) {
      if (_filterQuery.isEmpty) return true;
      return p.name.toLowerCase().contains(_filterQuery.toLowerCase());
    }).toList();

    final filteredLiked = likes.likedSongs.where((s) {
      if (_filterQuery.isEmpty) return true;
      final q = _filterQuery.toLowerCase();
      return s.trackName.toLowerCase().contains(q) ||
          s.artistName.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // Header ala Shopee (judul + search + tombol + Buat)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Koleksi Saya',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4B8E96),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => showCreatePlaylistDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text(
                    'Buat',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          // Search bar ala Shopee
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _filterQuery = v.trim()),
              decoration: InputDecoration(
                hintText: 'Cari playlist atau lagu disukai...',
                hintStyle:
                    const TextStyle(color: Color(0xFF93989D), fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Color(0xFF4B8E96), size: 20),
                suffixIcon: _filterQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _filterQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: cardColor,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
          ),

          // Filter Tab Bar ala Shopee
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _ShopeeTab(
                  label: 'Semua',
                  selected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                const SizedBox(width: 16),
                _ShopeeTab(
                  label: 'Playlist (${manager.playlists.length})',
                  selected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
                const SizedBox(width: 16),
                _ShopeeTab(
                  label: 'Disukai (${likes.likedSongs.length})',
                  selected: _selectedTab == 2,
                  onTap: () => setState(() => _selectedTab = 2),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Colors.grey.withValues(alpha: 0.18),
          ),

          // Body
          Expanded(
            child: _selectedTab == 2
                ? _buildLikedList(filteredLiked, textPrimary)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                    children: [
                      if (_selectedTab == 0) ...[
                        // Quick Access 2 kolom ala Shopee Shortcut Cards
                        Row(
                          children: [
                            Expanded(
                              child: _QuickCollectionTile(
                                title: 'Lagu Disukai',
                                countLabel: '${likes.likedSongs.length} lagu',
                                icon: Icons.favorite_rounded,
                                accentColor: const Color(0xFFE53935),
                                cardColor: cardColor,
                                textColor: textPrimary,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _SongCollectionDetailPage(
                                      title: 'Lagu Disukai',
                                      songs: likes.likedSongs,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _QuickCollectionTile(
                                title: 'Baru Diputar',
                                countLabel:
                                    '${player.recentlyPlayed.length} lagu',
                                icon: Icons.history_rounded,
                                accentColor: const Color(0xFF4B8E96),
                                cardColor: cardColor,
                                textColor: textPrimary,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _SongCollectionDetailPage(
                                      title: 'Baru Diputar',
                                      songs: player.recentlyPlayed,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Playlist Kamu',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            '${filteredPlaylists.length} koleksi',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF93989D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (filteredPlaylists.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.queue_music_rounded,
                                  size: 48, color: Color(0xFF93989D)),
                              const SizedBox(height: 10),
                              Text(
                                _filterQuery.isEmpty
                                    ? 'Belum ada playlist. Tekan "+ Buat" untuk mulai.'
                                    : 'Playlist "$_filterQuery" tidak ditemukan.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF93989D),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: filteredPlaylists.length,
                          itemBuilder: (context, index) {
                            final p = filteredPlaylists[index];
                            return _ShopeePlaylistCard(
                              playlist: p,
                              cardColor: cardColor,
                              textColor: textPrimary,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PlaylistDetailPage(playlistId: p.id),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLikedList(List<Song> songs, Color textPrimary) {
    if (songs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Belum ada lagu yang disukai.',
            style: TextStyle(color: textPrimary.withValues(alpha: 0.6)),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
      itemCount: songs.length,
      itemBuilder: (_, i) => SongCard(songs: songs, index: i),
    );
  }
}

class _ShopeeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ShopeeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? const Color(0xFF4B8E96) : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected ? const Color(0xFF4B8E96) : const Color(0xFF93989D),
          ),
        ),
      ),
    );
  }
}

class _QuickCollectionTile extends StatelessWidget {
  final String title;
  final String countLabel;
  final IconData icon;
  final Color accentColor;
  final Color cardColor;
  final Color textColor;
  final VoidCallback onTap;

  const _QuickCollectionTile({
    required this.title,
    required this.countLabel,
    required this.icon,
    required this.accentColor,
    required this.cardColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      elevation: 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      countLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF93989D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopeePlaylistCard extends StatelessWidget {
  final UserPlaylist playlist;
  final Color cardColor;
  final Color textColor;
  final VoidCallback onTap;

  const _ShopeePlaylistCard({
    required this.playlist,
    required this.cardColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final manager = context.read<PlaylistManager>();
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: _PlaylistMiniThumb(songs: playlist.songs),
                    ),
                    // Badge jumlah lagu ala Shopee tag di pojok
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${playlist.songs.length} lagu',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            playlist.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            playlist.songs.isEmpty
                                ? 'Kosong'
                                : playlist.songs.first.artistName,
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
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded,
                          size: 18, color: Color(0xFF93989D)),
                      onSelected: (value) {
                        if (value == 'rename') {
                          showCreatePlaylistDialog(context,
                              renameTarget: playlist);
                        } else if (value == 'delete') {
                          manager.deletePlaylist(playlist.id);
                        } else if (value == 'play' &&
                            playlist.songs.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MusicPlayerPage(
                                song: playlist.songs.first,
                                playlist: List.of(playlist.songs),
                                index: 0,
                              ),
                            ),
                          );
                        }
                      },
                      itemBuilder: (_) => [
                        if (playlist.songs.isNotEmpty)
                          const PopupMenuItem(
                            value: 'play',
                            child: Text('Putar Semua'),
                          ),
                        const PopupMenuItem(
                          value: 'rename',
                          child: Text('Ubah Nama'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus Playlist',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaylistMiniThumb extends StatelessWidget {
  final List<Song> songs;
  final double? size;
  const _PlaylistMiniThumb({required this.songs, this.size});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF2B2B2B) : const Color(0xFFE3ECEE);

    Widget content;
    if (songs.isEmpty) {
      content = Container(
        color: bg,
        child: const Center(
          child: Icon(
            Icons.library_music_rounded,
            color: Color(0xFF4B8E96),
            size: 32,
          ),
        ),
      );
    } else if (songs.length < 4) {
      content = CoverArt(songs.first.artworkUrl, size: size ?? 200, radius: 0);
    } else {
      content = GridView.count(
        crossAxisCount: 2,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(
          4,
          (i) => CoverArt(songs[i].artworkUrl, size: 100, radius: 0),
        ),
      );
    }

    if (size != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(width: size, height: size, child: content),
      );
    }
    return content;
  }
}

class PlaylistDetailPage extends StatelessWidget {
  final String playlistId;
  const PlaylistDetailPage({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<PlaylistManager>();
    final playlist =
        manager.playlists.where((p) => p.id == playlistId).firstOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: const Center(child: Text('Playlist sudah dihapus.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          IconButton(
            tooltip: 'Ubah nama',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                showCreatePlaylistDialog(context, renameTarget: playlist),
          ),
        ],
      ),
      body: Column(
        children: [
          if (playlist.songs.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4B8E96),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MusicPlayerPage(
                            song: playlist.songs.first,
                            playlist: List.of(playlist.songs),
                            index: 0,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Putar Semua'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final shuffled = List.of(playlist.songs)..shuffle();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MusicPlayerPage(
                              song: shuffled.first,
                              playlist: shuffled,
                              index: 0,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shuffle_rounded,
                          color: Color(0xFF4B8E96)),
                      label: Text(
                        'Acak',
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF112022),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: playlist.songs.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Belum ada lagu di playlist ini.\nTambahkan lagu dari Music Player!',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 40),
                    itemCount: playlist.songs.length,
                    itemBuilder: (_, i) => SongCard(
                      songs: playlist.songs,
                      index: i,
                      trailing: IconButton(
                        tooltip: 'Hapus dari playlist',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => manager.removeSongFromPlaylist(
                          playlist.id,
                          playlist.songs[i],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SongCollectionDetailPage extends StatelessWidget {
  final String title;
  final List<Song> songs;
  const _SongCollectionDetailPage({required this.title, required this.songs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: songs.isEmpty
          ? Center(child: Text('Belum ada lagu di $title.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 40),
              itemCount: songs.length,
              itemBuilder: (_, i) => SongCard(songs: songs, index: i),
            ),
    );
  }
}
