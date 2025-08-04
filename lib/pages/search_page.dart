import 'package:flutter/material.dart';
import '../services/youtube_service.dart';
import '../database/db_helper.dart';
import 'player_page.dart';

class SearchMusicPage extends StatefulWidget {
  final int userId; // ✅ Recibe el ID del usuario logueado

  SearchMusicPage({required this.userId});

  @override
  _SearchMusicPageState createState() => _SearchMusicPageState();
}

class _SearchMusicPageState extends State<SearchMusicPage> {
  final TextEditingController searchController = TextEditingController();
  List<Map<String, String>> results = [];
  final DBHelper db = DBHelper();

  void _searchMusic() async {
    final query = searchController.text;
    if (query.isEmpty) return;

    final youtubeResults = await YoutubeService.searchVideos(query);
    setState(() => results = youtubeResults);
  }

  void _playSong(Map<String, String> song) async {
    // Guarda en historial
    await db.insertSong(song['title']!, song['thumbnail']!, song['videoId']!, widget.userId);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerPage(
          videoId: song['videoId']!,
          userId: widget.userId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Buscar música")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Buscar canción o artista...",
                suffixIcon: IconButton(icon: Icon(Icons.search), onPressed: _searchMusic),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: results.isEmpty
                  ? Center(child: Text("Busca una canción para empezar"))
                  : ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final song = results[i];
                  return ListTile(
                    leading: Image.network(song['thumbnail']!),
                    title: Text(song['title']!),
                    onTap: () => _playSong(song),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
