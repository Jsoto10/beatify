import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerHandler extends BaseAudioHandler {
  final _player = AudioPlayer();

  AudioPlayerHandler() {
    // 🔥 Mantener notificación actualizada con el estado del reproductor
    _player.playbackEventStream.listen((event) {
      _broadcastState();
    });

    // ✅ Manejar el estado de finalización automática (cuando acaba la canción)
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        stop();
      }
    });
  }

  /// 🎧 Botones físicos (auriculares/bluetooth)
  @override
  Future<void> onMediaButtonEvent(MediaButton button) async {
    switch (button) {
      case MediaButton.media: // Play/Pause
        playbackState.value.playing ? pause() : play();
        break;
      case MediaButton.next:
        skipToNext();
        break;
      case MediaButton.previous:
        skipToPrevious();
        break;
      default:
        break;
    }
  }

  /// 🎵 Reproduce audio con metadatos y carátula
  Future<void> playAudio(
      String url, String title, String artist, String artworkUrl) async {
    // ✅ Actualiza notificación con carátula y datos
    mediaItem.add(
      MediaItem(
        id: url,
        album: "Beatify",
        title: title,
        artist: artist,
        artUri: Uri.parse(artworkUrl),
      ),
    );

    await _player.setUrl(url);
    await play();
  }

  /// ▶️ Play
  @override
  Future<void> play() async {
    await _player.play();
    _broadcastState();
  }

  /// ⏸ Pause
  @override
  Future<void> pause() async {
    await _player.pause();
    _broadcastState();
  }

  /// ⏹ Stop (detener audio y limpiar notificación)
  @override
  Future<void> stop() async {
    await _player.stop();
    _broadcastState();
    return super.stop();
  }

  /// 🔄 Actualiza la notificación y lockscreen
  void _broadcastState() {
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          _player.playing ? MediaControl.pause : MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        androidCompactActionIndices: const [1], // Play/Pause visible
        processingState: _mapProcessingState(_player.processingState),
        playing: _player.playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
      ),
    );
  }

  /// 🔄 Mapea estados de just_audio a audio_service
  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }
}
