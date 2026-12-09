import 'dart:async';
import 'package:flutter/material.dart';
import '../models/song_model.dart';
import '../services/ytmusic_api.dart';
import '../widget/catalog_results.dart';
import '../widget/song_card.dart';

class MusicPage extends StatefulWidget {
  final Album? album;
  final String? initialQuery;
  const MusicPage({super.key, this.album, this.initialQuery});
  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
  late TextEditingController _searchController;
  late String query;
  bool showAlbums = false;
  Timer? debounce;
  late Future<List<Song>> tracks;
  Future<List<Album>>? albumResults;
  static final List<String> _searchHistory = [];

  @override
  void initState() {
    super.initState();
    query = widget.initialQuery?.trim() ?? '';
    _searchController = TextEditingController(text: query);
    if (query.isNotEmpty) _recordSearch(query);
    tracks = loadTracks();
  }

  void _recordSearch(String q) {
    final trimmed = q.trim();
    if (trimmed.isEmpty) return;
    _searchHistory.removeWhere((e) => e.toLowerCase() == trimmed.toLowerCase());
    _searchHistory.insert(0, trimmed);
    if (_searchHistory.length > 6) {
      _searchHistory.removeRange(6, _searchHistory.length);
    }
  }

  Future<List<Song>> loadTracks() =>
      YtMusicApi.tracks(search: query, album: widget.album);

  Future<List<Album>> loadAlbums() => YtMusicApi.searchAlbums(query);

  void reload() => setState(() {
        if (query.isNotEmpty) _recordSearch(query);
        if (showAlbums && widget.album == null) {
          albumResults = loadAlbums();
        } else {
          tracks = loadTracks();
        }
      });

  Future<void> _onRefresh() async {
    reload();
    try {
      if (showAlbums && widget.album == null) {
        await albumResults;
      } else {
        await tracks;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
        appBar: AppBar(
          title: Text(
            album?.albumName ?? 'Music',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF112022),
            ),
          ),
        ),
        body: Column(children: [
          if (album == null) ...[
            Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E1E1E)
                            : Colors.white,
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF4B8E96)),
                        hintText: showAlbums ? 'Cari album' : 'Cari lagu...',
                        hintStyle: const TextStyle(color: Color(0xFF93989D)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        )),
                    onChanged: (value) {
                      query = value.trim();
                      debounce?.cancel();
                      debounce =
                          Timer(const Duration(milliseconds: 350), reload);
                    })),
            if (_searchHistory.isNotEmpty)
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _searchHistory.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final item = _searchHistory[idx];
                    return InputChip(
                      label: Text(item, style: const TextStyle(fontSize: 12)),
                      avatar: const Icon(Icons.history_rounded,
                          size: 14, color: Color(0xFF4B8E96)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        _searchController.text = item;
                        query = item;
                        reload();
                      },
                      onDeleted: () =>
                          setState(() => _searchHistory.removeAt(idx)),
                    );
                  },
                ),
              ),
            const SizedBox(height: 4),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  ChoiceChip(
                      label: const Text('Lagu'),
                      selected: !showAlbums,
                      selectedColor: const Color(0xFF4B8E96).withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        fontWeight: !showAlbums ? FontWeight.bold : FontWeight.normal,
                        color: !showAlbums
                            ? const Color(0xFF4B8E96)
                            : (isDark ? Colors.white70 : const Color(0xFF93989D)),
                      ),
                      onSelected: (_) {
                        if (!showAlbums) return;
                        setState(() {
                          showAlbums = false;
                          tracks = loadTracks();
                        });
                      }),
                  const SizedBox(width: 8),
                  ChoiceChip(
                      label: const Text('Album'),
                      selected: showAlbums,
                      selectedColor: const Color(0xFF4B8E96).withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        fontWeight: showAlbums ? FontWeight.bold : FontWeight.normal,
                        color: showAlbums
                            ? const Color(0xFF4B8E96)
                            : (isDark ? Colors.white70 : const Color(0xFF93989D)),
                      ),
                      onSelected: (_) {
                        if (showAlbums) return;
                        setState(() {
                          showAlbums = true;
                          albumResults = loadAlbums();
                        });
                      }),
                ])),
            const SizedBox(height: 8),
          ] else
            ListTile(
                leading: CoverArt(album.artworkUrl, size: 52),
                title: Text(album.artistName),
                subtitle: Text(album.year.isNotEmpty
                    ? 'Album YouTube Music · ${album.year}'
                    : 'Album di YouTube Music')),
          Expanded(
              child: RefreshIndicator(
                  color: const Color(0xFF4B8E96),
                  onRefresh: _onRefresh,
                  child: showAlbums && album == null
                      ? CatalogResults<Album>(
                          future: albumResults ??= loadAlbums(),
                          retry: reload,
                          content: (albums) => ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: albums.length,
                              itemBuilder: (_, index) {
                                final item = albums[index];
                                return ListTile(
                                    leading: CoverArt(item.artworkUrl),
                                    title: Text(item.albumName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    subtitle: Text(
                                        [
                                          item.artistName,
                                          if (item.year.isNotEmpty) item.year,
                                        ].where((s) => s.isNotEmpty).join(' · '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                MusicPage(album: item))));
                              }))
                      : CatalogResults<Song>(
                          future: tracks,
                          retry: reload,
                          content: (songs) => ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: songs.length,
                              itemBuilder: (_, index) =>
                                  SongCard(songs: songs, index: index))))),
        ]));
  }
}
