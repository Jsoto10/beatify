import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:provider/provider.dart';
import '../database/db_helper.dart';
import '../services/youtube_service.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';

class PlayerPage extends StatefulWidget {
  final String? videoId;
  final YoutubePlayerController? existingController;
  final int userId;

  PlayerPage({required this.videoId, required this.userId})
      : existingController = null;

  PlayerPage.reuseController({required this.existingController, required this.userId})
      : videoId = null;

  @override
  _PlayerPageState createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> with SingleTickerProviderStateMixin {
  late YoutubePlayerController _controller;
  final DBHelper db = DBHelper();
  List<Map<String, String>> similarSongs = [];
  int currentIndex = 0;
  bool isLoadingSimilar = true;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);

    // Animación para el icono de reproducción
    _animationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400));

    if (playerProvider.controller != null) {
      _controller = playerProvider.controller!;
      if (widget.videoId != null && _controller.metadata.videoId != widget.videoId) {
        _controller.load(widget.videoId!);
      }
    } else {
      _controller = YoutubePlayerController(
        initialVideoId: widget.videoId ?? '',
        flags: YoutubePlayerFlags(autoPlay: true),
      );
      playerProvider.setController(_controller);
    }

    if (widget.videoId != null) {
      playerProvider.playVideo(
        widget.videoId!,
        "Canción reproducida",
        "https://img.youtube.com/vi/${widget.videoId}/0.jpg",
      );
      _saveToHistory();
      _loadSimilarSongs(widget.videoId!);
    }

    _controller.addListener(_videoListener);
  }

  Future<void> _saveToHistory() async {
    await db.insertSong(
      "Canción reproducida",
      "https://img.youtube.com/vi/${_controller.metadata.videoId}/0.jpg",
      _controller.metadata.videoId,
      widget.userId,
    );
  }

  Future<void> _loadSimilarSongs(String videoId) async {
    final details = await YoutubeService.getVideoDetails(videoId);
    final artist = details["channel"] ?? "";
    final results = await YoutubeService.searchVideos(artist, maxResults: 50);

    setState(() {
      similarSongs = results;
      currentIndex = similarSongs.indexWhere((song) => song["videoId"] == videoId);
      if (currentIndex == -1) currentIndex = 0;
      isLoadingSimilar = false;
    });
  }

  void _videoListener() {
    if (_controller.value.playerState == PlayerState.ended) {
      _playNext();
    }
    // Controla animación del icono play/pause
    if (_controller.value.isPlaying) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _playNext() {
    if (similarSongs.isNotEmpty && currentIndex < similarSongs.length - 1) {
      currentIndex++;
      _playSong(similarSongs[currentIndex]);
    }
  }

  void _playPrevious() {
    if (similarSongs.isNotEmpty && currentIndex > 0) {
      currentIndex--;
      _playSong(similarSongs[currentIndex]);
    }
  }

  void _playSong(Map<String, String> song) {
    _controller.load(song["videoId"]!);
    _saveToHistory();
    _loadSimilarSongs(song["videoId"]!);
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final cardColor = isDark ? Colors.grey[900]! : Colors.grey[200]!;

    return GestureDetector(
      onVerticalDragUpdate: (details) async {
        if (details.primaryDelta! > 20) {
          final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
          if (_controller.value.isPlaying) {
            final videoId = _controller.metadata.videoId;
            final title = _controller.metadata.title;
            final thumbnail = "https://img.youtube.com/vi/$videoId/0.jpg";
            _controller.pause();
            await playerProvider.playInBackground(videoId, title, thumbnail);
          }
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        body: YoutubePlayerBuilder(
          player: YoutubePlayer(controller: _controller),
          builder: (context, player) {
            return Column(
              children: [
                player,
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.skip_previous, color: textColor, size: 40),
                      onPressed: _playPrevious,
                    ),
                    AnimatedSwitcher(
                      duration: Duration(milliseconds: 300),
                      child: IconButton(
                        key: ValueKey(_controller.value.isPlaying),
                        icon: RotationTransition(
                          turns: Tween(begin: 0.0, end: 0.1).animate(_animationController),
                          child: Icon(
                            _controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                            color: textColor,
                            size: 60,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _controller.value.isPlaying
                                ? _controller.pause()
                                : _controller.play();
                          });
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.skip_next, color: textColor, size: 40),
                      onPressed: _playNext,
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Text(
                  "🎵 Sugerencias similares",
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: isLoadingSimilar
                      ? Center(child: CircularProgressIndicator(color: textColor))
                      : ListView.builder(
                    itemCount: similarSongs.length,
                    itemBuilder: (context, index) {
                      final song = similarSongs[index];
                      final isPlaying = index == currentIndex;
                      return GestureDetector(
                        onTap: () {
                          currentIndex = index;
                          _playSong(song);
                        },
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                          decoration: BoxDecoration(
                            color: isPlaying ? Colors.deepPurple.withOpacity(0.3) : cardColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(song["thumbnail"]!,
                                  width: 90, fit: BoxFit.cover),
                            ),
                            title: Text(
                              song["title"]!,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: isPlaying
                                ? Icon(Icons.equalizer, color: Colors.greenAccent)
                                : Icon(Icons.play_arrow, color: textColor),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
