import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:audio_service/audio_service.dart';
import 'package:provider/provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart'; // ✅ Para extraer audio

class PlayerProvider with ChangeNotifier {
  YoutubePlayerController? _controller;
  String? _currentVideoId;
  String? _currentTitle;
  String? _thumbnail;

  AudioHandler? _audioHandler;

  YoutubePlayerController? get controller => _controller;
  String? get currentVideoId => _currentVideoId;
  String? get currentTitle => _currentTitle;
  String? get thumbnail => _thumbnail;
  bool get isPlaying => _audioHandler?.playbackState.value.playing ?? false;

  /// Inicializa el audio handler para reproducción en segundo plano
  void init(AudioHandler audioHandler) {
    _audioHandler = audioHandler;
  }

  /// Reproduce video y también inicia audio en segundo plano
  Future<void> playVideo(String videoId, String title, String thumbnail) async {
    // 🎥 Configuración del reproductor de video
    if (_controller == null) {
      _controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: YoutubePlayerFlags(autoPlay: true),
      );
    } else {
      _controller!.load(videoId);
    }

    _currentVideoId = videoId;
    _currentTitle = title;
    _thumbnail = thumbnail;

    // 🎵 También reproducimos el audio en segundo plano
    await playInBackground(videoId, title, thumbnail);

    notifyListeners();
  }

  /// ✅ Reproduce solo el audio en segundo plano (cuando se minimiza el video)
  Future<void> playInBackground(String videoId, String title, String thumbnail) async {
    if (_audioHandler != null) {
      final audioUrl = await _fetchAudioUrl(videoId);
      if (audioUrl.isEmpty) return;

      await _audioHandler!.stop(); // Detener cualquier pista previa
      await _audioHandler!.playMediaItem(
        MediaItem(
          id: audioUrl,
          album: "Beatify",
          title: title,
          artUri: Uri.parse(thumbnail),
        ),
      );
    }
  }

  /// 🔊 Extrae la URL de audio usando youtube_explode_dart
  Future<String> _fetchAudioUrl(String videoId) async {
    try {
      final yt = YoutubeExplode();
      final manifest = await yt.videos.streamsClient.getManifest(videoId);
      final audioStreamInfo = manifest.audioOnly.withHighestBitrate();
      yt.close();
      return audioStreamInfo.url.toString();
    } catch (e) {
      print("Error obteniendo audio: $e");
      return "";
    }
  }

  /// Reusa el controlador existente al reabrir el PlayerPage
  void setController(YoutubePlayerController controller) {
    _controller = controller;
    notifyListeners();
  }

  /// Pausa tanto video como audio en segundo plano
  void pause() {
    _controller?.pause();
    _audioHandler?.pause();
    notifyListeners();
  }

  /// Reanuda video y audio
  void resume() {
    _controller?.play();
    _audioHandler?.play();
    notifyListeners();
  }

  /// Detiene todo (video + audio)
  void stop() {
    _controller?.pause();
    _audioHandler?.stop();
    notifyListeners();
  }

  /// 🎵 MiniPlayer persistente
  Widget buildMiniPlayer(BuildContext context) {
    if (_currentTitle == null) return SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        // ✅ Reabrir el reproductor reutilizando el controlador
        Navigator.pushNamed(context, '/player', arguments: this);
      },
      child: Container(
        color: Colors.grey[900],
        height: 70,
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            // Miniatura
            if (_thumbnail != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _thumbnail!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
            SizedBox(width: 10),

            // Título
            Expanded(
              child: Text(
                _currentTitle ?? '',
                style: TextStyle(color: Colors.white, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Botón Play/Pause
            IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                color: Colors.white,
                size: 35,
              ),
              onPressed: () {
                isPlaying ? pause() : resume();
              },
            ),
          ],
        ),
      ),
    );
  }
}
