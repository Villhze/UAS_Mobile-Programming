import 'package:dart_ytmusic_api/types.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dimusic/models/song_model.dart';
import 'package:dimusic/services/lyrics_api.dart';

void main() {
  final song = Song.fromYtSong(
    SongDetailed(
      type: 'SONG',
      videoId: '5F28ye50-Kc',
      name: 'Teh Hijau',
      artist: ArtistBasic(artistId: 'UC123', name: 'Tulus'),
      album: AlbumBasic(albumId: 'MPREb_RVAbNZdUasD', name: 'Teh Hijau'),
      duration: 213,
      thumbnails: [
        ThumbnailFull(
          url: 'https://lh3.googleusercontent.com/abc=w60-h60-l90-rj',
          width: 60,
          height: 60,
        ),
        ThumbnailFull(
          url: 'https://lh3.googleusercontent.com/abc=w120-h120-l90-rj',
          width: 120,
          height: 120,
        ),
      ],
    ),
  );

  test('YouTube Music song maps metadata and upscales thumbnail', () {
    expect(song.id, '5F28ye50-Kc');
    expect(song.trackName, 'Teh Hijau');
    expect(song.artistId, 'UC123');
    expect(song.artistName, 'Tulus');
    expect(song.albumId, 'MPREb_RVAbNZdUasD');
    expect(song.albumName, 'Teh Hijau');
    expect(
      song.artworkUrl,
      'https://lh3.googleusercontent.com/abc=w544-h544-l90-rj',
    );
    expect(song.duration, const Duration(seconds: 213));
  });

  test('YouTube Music album maps albumId, playlistId, and year', () {
    final album = Album.fromYtAlbum(
      AlbumDetailed(
        type: 'ALBUM',
        albumId: 'MPREb_UEThOaH7e9r',
        playlistId: 'OLAK5uy_test',
        name: 'Cinta Luar Biasa',
        artist: ArtistBasic(artistId: 'UC456', name: 'Andmesh'),
        year: 2019,
        thumbnails: [
          ThumbnailFull(
            url: 'https://lh3.googleusercontent.com/alb=w120-h120-l90-rj',
            width: 120,
            height: 120,
          ),
        ],
      ),
    );
    expect(album.id, 'MPREb_UEThOaH7e9r');
    expect(album.playlistId, 'OLAK5uy_test');
    expect(album.albumName, 'Cinta Luar Biasa');
    expect(album.artistName, 'Andmesh');
    expect(album.year, '2019');
    expect(
      album.artworkUrl,
      'https://lh3.googleusercontent.com/alb=w544-h544-l90-rj',
    );
  });

  test('LRCLIB matches song metadata cleanly', () {
    final row = {
      'artistName': 'Tulus',
      'trackName': 'Teh Hijau',
      'duration': 213,
      'plainLyrics': 'Lirik lagu Teh Hijau'
    };
    expect(
        LyricsApi.match(song, [
          {...row, 'duration': 260}
        ]),
        isNull);
    expect(
        LyricsApi.match(song, [
          {...row, 'artistName': 'Artis Lain'}
        ]),
        isNull);
    expect(LyricsApi.match(song, [row]), 'Lirik lagu Teh Hijau');
    expect(
        LyricsApi.match(song, [
          {...row, 'instrumental': true}
        ]),
        'Instrumental');
  });
}
