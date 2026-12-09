import 'package:dart_ytmusic_api/types.dart';

String upscaleThumbnail(String url) {
  if (url.isEmpty) return '';
  return url.replaceAll(
    RegExp(r'=w\d+-h\d+[^&\s]*'),
    '=w544-h544-l90-rj',
  );
}

String _bestThumbnail(List<ThumbnailFull> thumbnails) {
  if (thumbnails.isEmpty) return '';
  final sorted = [...thumbnails]..sort((a, b) => a.width.compareTo(b.width));
  return upscaleThumbnail(sorted.last.url);
}

class Album {
  final String id;
  final String playlistId;
  final String albumName;
  final String artistName;
  final String artworkUrl;
  final String year;

  const Album({
    required this.id,
    this.playlistId = '',
    required this.albumName,
    required this.artistName,
    required this.artworkUrl,
    this.year = '',
  });

  factory Album.fromYtAlbum(AlbumDetailed album) {
    return Album(
      id: album.albumId,
      playlistId: album.playlistId,
      albumName: album.name.isEmpty ? 'Tanpa judul' : album.name,
      artistName: album.artist.name,
      artworkUrl: _bestThumbnail(album.thumbnails),
      year: album.year?.toString() ?? '',
    );
  }
}

class Song {
  final String id;
  final String trackName;
  final String artistId;
  final String artistName;
  final String albumId;
  final String albumName;
  final String artworkUrl;
  final Duration duration;

  const Song({
    required this.id,
    required this.trackName,
    required this.artistId,
    required this.artistName,
    required this.albumId,
    required this.albumName,
    required this.artworkUrl,
    required this.duration,
  });

  factory Song.fromYtSong(SongDetailed song, {Album? album}) {
    return Song(
      id: song.videoId,
      trackName: song.name.isEmpty ? 'Tanpa judul' : song.name,
      artistId: song.artist.artistId ?? '',
      artistName: song.artist.name,
      albumId: album?.id ?? song.album?.albumId ?? '',
      albumName: album?.albumName ?? song.album?.name ?? '',
      artworkUrl: _bestThumbnail(song.thumbnails).isNotEmpty
          ? _bestThumbnail(song.thumbnails)
          : (album?.artworkUrl ?? ''),
      duration: Duration(seconds: song.duration ?? 0),
    );
  }

  factory Song.fromYtVideo(VideoDetailed video, {Album? album}) {
    return Song(
      id: video.videoId,
      trackName: video.name.isEmpty ? 'Tanpa judul' : video.name,
      artistId: video.artist.artistId ?? '',
      artistName: video.artist.name,
      albumId: album?.id ?? '',
      albumName: album?.albumName ?? '',
      artworkUrl: _bestThumbnail(video.thumbnails).isNotEmpty
          ? _bestThumbnail(video.thumbnails)
          : (album?.artworkUrl ?? ''),
      duration: Duration(seconds: video.duration ?? 0),
    );
  }

  factory Song.fromUpNext(UpNextsDetails item) {
    return Song(
      id: item.videoId,
      trackName: item.title.isEmpty ? 'Tanpa judul' : item.title,
      artistId: item.artists.artistId ?? '',
      artistName: item.artists.name,
      albumId: item.album?.albumId ?? '',
      albumName: item.album?.name ?? '',
      artworkUrl: _bestThumbnail(item.thumbnails),
      duration: Duration(seconds: item.duration),
    );
  }

  static String formatTime(Duration duration) =>
      '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
}
