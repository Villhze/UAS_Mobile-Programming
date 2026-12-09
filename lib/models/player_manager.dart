import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../services/lyrics_api.dart';
import 'song_model.dart';

enum RepeatMode { off, all, one }

class PlayerManager extends ChangeNotifier {
  static const String _appOrigin = 'https://com.example.uts';
  static const MethodChannel _mediaChannel =
      MethodChannel('com.example.uts/media_service');

  WebViewController? _webView;
  bool _playerReady = false;
  List<Song> _queue = const [];
  int _index = 0;
  int _ytState = -1; // -1 unstarted, 0 ended, 1 playing, 2 paused, 3 buffering
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _dragging = false;
  bool _shuffle = false;
  RepeatMode _repeatMode = RepeatMode.off;
  final List<Song> _recentlyPlayed = [];
  final Random _random = Random();
  String? _error;
  Future<LyricsResult?>? _lyricsResult;
  Timer? _loadWatchdog;

  PlayerManager() {
    _mediaChannel.setMethodCallHandler(_handleNativeAction);
  }

  WebViewController? get webView => _webView;
  List<Song> get queue => List.unmodifiable(_queue);
  List<Song> get recentlyPlayed => List.unmodifiable(_recentlyPlayed);
  int get index => _index;
  Song? get currentSong =>
      _queue.isNotEmpty && _index >= 0 && _index < _queue.length
          ? _queue[_index]
          : null;
  bool get hasSong => currentSong != null;
  bool get isPlaying => _ytState == 1;
  bool get isBuffering => _ytState == 3;
  bool get isEnded => _ytState == 0;
  bool get isShuffle => _shuffle;
  RepeatMode get repeatMode => _repeatMode;
  bool get hasPrevious =>
      _queue.isNotEmpty && (_index > 0 || _repeatMode == RepeatMode.all);
  bool get hasNext =>
      _queue.isNotEmpty &&
      (_index + 1 < _queue.length ||
          _repeatMode == RepeatMode.all ||
          (_shuffle && _queue.length > 1));
  Duration get position => _position;
  Duration get duration =>
      _duration > Duration.zero ? _duration : (currentSong?.duration ?? Duration.zero);
  String? get error => _error;
  Future<LyricsResult?>? get lyricsResult => _lyricsResult;
  Future<String?>? get lyrics => _lyricsResult?.then((r) => r?.plainText);

  Future<void> _handleNativeAction(MethodCall call) async {
    if (call.method != 'action') return;
    switch (call.arguments) {
      case 'play_pause':
        await togglePlayPause();
        break;
      case 'next':
        await next();
        break;
      case 'previous':
        await previous();
        break;
      case 'stop':
        await stop();
        break;
    }
  }

  WebViewController _ensureWebView() {
    if (_webView != null) return _webView!;

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..addJavaScriptChannel(
        'DimusicYT',
        onMessageReceived: (msg) => _handlePlayerEvent(msg.message),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (req) {
            final uri = Uri.tryParse(req.url);
            final host = uri?.host ?? '';
            if (host.contains('youtube.com') ||
                host.contains('youtube-nocookie.com') ||
                host.contains('googlevideo.com') ||
                host.contains('ytimg.com') ||
                host.contains('com.example.uts') ||
                req.url == 'about:blank') {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );

    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    }

    _webView = controller;
    return controller;
  }

  String _buildPlayerHtml(String videoId) {
    final safeId = jsonEncode(videoId);
    final safeOrigin = jsonEncode(_appOrigin);
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="referrer" content="strict-origin-when-cross-origin" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 1px;
      height: 1px;
      background: #000;
      overflow: hidden;
    }
    #player {
      width: 1px !important;
      height: 1px !important;
    }
  </style>
</head>
<body>
  <div id="player"></div>
  <script src="https://www.youtube.com/iframe_api"></script>
  <script>
    var player;
    var progressTimer;
    function post(payload) {
      if (window.DimusicYT) {
        DimusicYT.postMessage(JSON.stringify(payload));
      }
    }
    function unmuteAndMaxVolume() {
      if (!player) return;
      try {
        if (player.unMute) player.unMute();
        if (player.setVolume) player.setVolume(100);
      } catch (e) {}
    }
    function onYouTubeIframeAPIReady() {
      player = new YT.Player('player', {
        width: '1',
        height: '1',
        videoId: $safeId,
        host: 'https://www.youtube.com',
        playerVars: {
          autoplay: 1,
          controls: 0,
          playsinline: 1,
          enablejsapi: 1,
          rel: 0,
          fs: 0,
          mute: 0,
          vq: 'tiny',
          iv_load_policy: 3,
          modestbranding: 1,
          origin: $safeOrigin,
          widget_referrer: $safeOrigin
        },
        events: {
          onReady: function(e) {
            unmuteAndMaxVolume();
            try {
              if (e.target.setPlaybackQuality) e.target.setPlaybackQuality('small');
            } catch (err) {}
            post({ type: 'ready', duration: e.target.getDuration() || 0 });
            try { e.target.playVideo(); } catch (err) {}
            if (progressTimer) clearInterval(progressTimer);
            progressTimer = setInterval(function() {
              if (!player || !player.getCurrentTime) return;
              try {
                if (player.isMuted && player.isMuted()) {
                  player.unMute();
                  player.setVolume(100);
                }
              } catch (err) {}
              post({
                type: 'progress',
                position: player.getCurrentTime() || 0,
                duration: player.getDuration() || 0
              });
            }, 500);
          },
          onStateChange: function(e) {
            if (e.data === 1 || e.data === 3) {
              unmuteAndMaxVolume();
            }
            post({
              type: 'state',
              state: e.data,
              duration: (e.target && e.target.getDuration) ? (e.target.getDuration() || 0) : 0
            });
          },
          onError: function(e) {
            post({ type: 'error', code: e.data });
          }
        }
      });
    }
    function loadTrack(id) {
      if (player) {
        try {
          if (player.loadVideoById) {
            player.loadVideoById({
              videoId: id,
              suggestedQuality: 'small'
            });
          }
          unmuteAndMaxVolume();
          if (player.playVideo) player.playVideo();
          post({ type: 'load_dispatched', videoId: id });
        } catch (err) {
          post({ type: 'error', code: 'load_exception' });
        }
      } else {
        post({ type: 'error', code: 'player_null' });
      }
    }
    function playTrack() {
      if (player) {
        unmuteAndMaxVolume();
        try {
          if (player.playVideo) player.playVideo();
        } catch (err) {}
      }
    }
    function pauseTrack() {
      if (player && player.pauseVideo) {
        try { player.pauseVideo(); } catch (err) {}
      }
    }
  </script>
</body>
</html>
''';
  }

  Future<void> playQueue(List<Song> songs, int startIndex) async {
    if (songs.isEmpty) return;
    final clampedIndex = startIndex.clamp(0, songs.length - 1);
    final requested = songs[clampedIndex];

    // Jika lagu yang sama sedang aktif, lanjutkan tanpa mengulang dari 0:00
    if (currentSong?.id == requested.id && _webView != null && _error == null) {
      _queue = List.of(songs);
      _index = clampedIndex;
      notifyListeners();
      if (!isPlaying && !isBuffering) {
        await play();
      }
      return;
    }

    _queue = List.of(songs);
    _index = clampedIndex;
    await _loadCurrentTrack();
  }

  Future<void> _loadCurrentTrack() async {
    final song = currentSong;
    if (song == null) return;

    _position = Duration.zero;
    _duration = song.duration;
    _ytState = 3;
    _error = null;
    _lyricsResult = LyricsApi.findRich(song);
    _recordRecentlyPlayed(song);

    final webView = _ensureWebView();
    notifyListeners();
    _syncNativeNotification();

    _loadWatchdog?.cancel();
    _loadWatchdog = Timer(const Duration(seconds: 4), () {
      if (_ytState != 1 && _error == null) {
        // Jika dalam 4 detik belum aktif, fallback recreate html
        _playerReady = false;
        final current = currentSong;
        if (current != null && _webView != null) {
          _webView!.loadHtmlString(
            _buildPlayerHtml(current.id),
            baseUrl: '$_appOrigin/',
          );
        }
      }
    });

    if (_playerReady) {
      try {
        await webView.runJavaScript('loadTrack(${jsonEncode(song.id)});');
      } catch (_) {
        _playerReady = false;
        await webView.loadHtmlString(
          _buildPlayerHtml(song.id),
          baseUrl: '$_appOrigin/',
        );
      }
    } else {
      await webView.loadHtmlString(
        _buildPlayerHtml(song.id),
        baseUrl: '$_appOrigin/',
      );
    }
  }

  void _handlePlayerEvent(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return;
      final type = data['type'];
      if (type == 'ready') {
        final dur = (data['duration'] as num?)?.toDouble() ?? 0;
        _playerReady = true;
        _loadWatchdog?.cancel();
        if (dur > 0) _duration = Duration(milliseconds: (dur * 1000).round());
        notifyListeners();
      } else if (type == 'state') {
        final state = (data['state'] as num?)?.toInt() ?? -1;
        final dur = (data['duration'] as num?)?.toDouble() ?? 0;
        _ytState = state;
        if (state == 1) {
          _loadWatchdog?.cancel();
        }
        if (dur > 0) _duration = Duration(milliseconds: (dur * 1000).round());
        if (state == 1 || state == 3) _error = null;
        notifyListeners();
        _syncNativeNotification();

        if (state == 0) {
          if (_repeatMode == RepeatMode.one) {
            play();
          } else if (hasNext) {
            next();
          }
        }
      } else if (type == 'progress' && !_dragging) {
        final pos = (data['position'] as num?)?.toDouble() ?? 0;
        final dur = (data['duration'] as num?)?.toDouble() ?? 0;
        _position = Duration(milliseconds: (pos * 1000).round());
        if (dur > 0) _duration = Duration(milliseconds: (dur * 1000).round());
        notifyListeners();
      } else if (type == 'error') {
        final code = data['code'];
        _loadWatchdog?.cancel();
        if (code == 'load_exception' || code == 'player_null' || code == 'load_failed') {
          // Recover otomatis jika instance player JS bermasalah
          _playerReady = false;
          final current = currentSong;
          if (current != null && _webView != null) {
            _webView!.loadHtmlString(
              _buildPlayerHtml(current.id),
              baseUrl: '$_appOrigin/',
            );
          }
          return;
        }

        _ytState = -1;
        if (code == 150 || code == 101) {
          _error = 'Lagu ini dibatasi oleh YouTube untuk disematkan (kode $code).';
          if (hasNext) {
            Future.delayed(const Duration(seconds: 2), () {
              if (hasNext) next();
            });
          }
        } else {
          _error = 'Lagu tidak dapat diputar di YouTube Player (kode $code).';
        }
        notifyListeners();
        _syncNativeNotification();
      }
    } catch (_) {
      // Abaikan pesan yang tidak valid
    }
  }

  Future<void> play() async {
    final webView = _webView;
    if (webView == null) return;
    if (_ytState == 0) {
      await webView.runJavaScript(
        'if (player) { player.seekTo(0, true); unmuteAndMaxVolume(); player.playVideo(); }',
      );
    } else {
      await webView.runJavaScript('playTrack();');
    }
  }

  Future<void> pause() async {
    final webView = _webView;
    if (webView == null) return;
    await webView.runJavaScript('pauseTrack();');
  }

  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  void _recordRecentlyPlayed(Song song) {
    _recentlyPlayed.removeWhere((s) => s.id == song.id);
    _recentlyPlayed.insert(0, song);
    if (_recentlyPlayed.length > 12) {
      _recentlyPlayed.removeRange(12, _recentlyPlayed.length);
    }
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        break;
    }
    notifyListeners();
  }

  Future<void> next() async {
    if (!hasNext) return;
    if (_shuffle && _queue.length > 1) {
      int nextIdx;
      do {
        nextIdx = _random.nextInt(_queue.length);
      } while (nextIdx == _index);
      _index = nextIdx;
    } else if (_index + 1 < _queue.length) {
      _index++;
    } else if (_repeatMode == RepeatMode.all) {
      _index = 0;
    }
    await _loadCurrentTrack();
  }

  Future<void> previous() async {
    if (!hasPrevious) return;
    if (_index > 0) {
      _index--;
    } else if (_repeatMode == RepeatMode.all && _queue.isNotEmpty) {
      _index = _queue.length - 1;
    }
    await _loadCurrentTrack();
  }

  void beginSeek() {
    _dragging = true;
  }

  void updateSeekPreview(Duration position) {
    _position = position;
    notifyListeners();
  }

  Future<void> commitSeek(Duration position) async {
    _position = position;
    _dragging = false;
    notifyListeners();
    final webView = _webView;
    if (webView != null) {
      await webView.runJavaScript(
        'if (player && player.seekTo) player.seekTo(${position.inMilliseconds / 1000}, true);',
      );
    }
  }

  void reloadLyrics() {
    final song = currentSong;
    if (song == null) return;
    _lyricsResult = LyricsApi.findRich(song);
    notifyListeners();
  }

  Future<void> stop() async {
    _loadWatchdog?.cancel();
    final webView = _webView;
    _playerReady = false;
    _webView = null;
    _queue = const [];
    _index = 0;
    _ytState = -1;
    _position = Duration.zero;
    _duration = Duration.zero;
    _error = null;
    _lyricsResult = null;
    notifyListeners();
    if (webView != null) {
      try {
        await webView.loadHtmlString('<html></html>');
      } catch (_) {}
    }
    _stopNativeNotification();
  }

  Future<void> _syncNativeNotification() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final song = currentSong;
    if (song == null) {
      await _stopNativeNotification();
      return;
    }
    try {
      await _mediaChannel.invokeMethod('updateNotification', {
        'title': song.trackName,
        'artist': song.artistName,
        'isPlaying': isPlaying || isBuffering,
      });
    } catch (_) {
      // Abaikan pada environment test atau platform tanpa channel native
    }
  }

  Future<void> _stopNativeNotification() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _mediaChannel.invokeMethod('stopService');
    } catch (_) {}
  }

  @override
  void dispose() {
    _loadWatchdog?.cancel();
    _mediaChannel.setMethodCallHandler(null);
    _stopNativeNotification();
    super.dispose();
  }
}
