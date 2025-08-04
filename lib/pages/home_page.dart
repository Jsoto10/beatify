import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/youtube_service.dart';
import 'player_page.dart';
import 'search_page.dart';
import 'history_page.dart';
import 'profile_page.dart';
import '../providers/player_provider.dart';

class HomePage extends StatefulWidget {
  final int userId;
  final String username;

  const HomePage({Key? key, required this.userId, required this.username}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  List<Map<String, String>> recommendedSongs = [];
  String selectedGenre = "Todo";

  final List<String> genres = ["Todo", "Música", "Reggaetón", "Cumbias", "Mixes", "Salsa", "Bachatas"];

  @override
  void initState() {
    super.initState();
    _loadRecommendedSongs("Top hits 2024");
  }

  Future<void> _loadRecommendedSongs(String query) async {
    final results = await YoutubeService.searchVideos(query, maxResults: 50);
    setState(() {
      recommendedSongs = results;
    });
  }

  void _onGenreSelected(String genre) {
    setState(() {
      selectedGenre = genre;
    });
    if (genre == "Todo") {
      _loadRecommendedSongs("Top hits 2024");
    } else {
      _loadRecommendedSongs(genre);
    }
  }

  void _onBottomNavTap(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HistoryPage(userId: widget.userId)),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProfilePage(username: widget.username)),
      );
    }
    setState(() => _selectedIndex = index);
  }

  void _playSong(Map<String, String> song) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerPage(videoId: song["videoId"]!, userId: widget.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Colores dinámicos según el tema
    final bool isDark = themeProvider.isDarkMode;
    final Color bgColor = isDark ? Colors.black : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color cardColor = isDark ? Colors.grey[900]! : Colors.grey[100]!;
    final Color chipBg = isDark ? Colors.grey[850]! : Colors.grey[300]!;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          "Hola, ${widget.username}",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: textColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SearchMusicPage(userId: widget.userId)),
              );
            },
          )
        ],
      ),
      body: Stack(
        children: [
          // 🔥 Lista principal de canciones
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔥 Chips de géneros
              Container(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: genres.length,
                  itemBuilder: (context, index) {
                    final genre = genres[index];
                    final isSelected = genre == selectedGenre;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ChoiceChip(
                        label: Text(
                          genre,
                          style: TextStyle(
                            color: isSelected ? Colors.black : textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Colors.white,
                        backgroundColor: chipBg,
                        onSelected: (_) => _onGenreSelected(genre),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10),

              // 🎵 Lista de canciones estilo YouTube
              Expanded(
                child: recommendedSongs.isEmpty
                    ? Center(child: CircularProgressIndicator(color: isDark ? Colors.white : Colors.deepPurple))
                    : ListView.builder(
                  itemCount: recommendedSongs.length,
                  itemBuilder: (context, index) {
                    final song = recommendedSongs[index];
                    return GestureDetector(
                      onTap: () => _playSong(song),
                      child: Card(
                        color: cardColor,
                        elevation: 0,
                        margin: EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                song["thumbnail"]!,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                song["title"]!,
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // 🎶 Mini Reproductor flotante
          // Reemplaza SOLO la parte del Mini Reproductor flotante:
          if (playerProvider.controller != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlayerPage.reuseController(
                        existingController: playerProvider.controller!,
                        userId: widget.userId,
                      ),
                    ),
                  );
                },
                child: Container(
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  height: 70,
                  child: Row(
                    children: [
                      if (playerProvider.thumbnail != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            playerProvider.thumbnail!,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        SizedBox(width: 70, height: 70),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            playerProvider.currentTitle ?? "Reproduciendo ahora...",
                            style: TextStyle(color: textColor),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),

                      // 🎵 Icono Play/Pause animado
                      AnimatedSwitcher(
                        duration: Duration(milliseconds: 300),
                        child: IconButton(
                          key: ValueKey(playerProvider.controller!.value.isPlaying),
                          icon: playerProvider.controller!.value.isPlaying
                              ? Icon(Icons.pause_circle_filled, color: textColor, size: 35)
                              : Icon(Icons.play_circle_fill, color: textColor, size: 35),
                          onPressed: () {
                            if (playerProvider.controller!.value.isPlaying) {
                              playerProvider.controller!.pause();
                            } else {
                              playerProvider.controller!.play();
                            }
                            setState(() {}); // 🔄 Refresca el estado
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: bgColor,
        selectedItemColor: isDark ? Colors.white : Colors.deepPurple,
        unselectedItemColor: isDark ? Colors.grey : Colors.black54,
        onTap: _onBottomNavTap,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "Historial"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Tú"),
        ],
      ),
    );
  }
}
