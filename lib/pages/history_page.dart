import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/db_helper.dart';
import '../providers/theme_provider.dart';
import 'player_page.dart';

class HistoryPage extends StatefulWidget {
  final int userId;
  const HistoryPage({Key? key, required this.userId}) : super(key: key);

  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DBHelper db = DBHelper();
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await db.getHistory(widget.userId);
    setState(() {
      history = data;
    });
  }

  void _playSong(Map<String, dynamic> song) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerPage(
          videoId: song['videoId'],
          userId: widget.userId,
        ),
      ),
    ).then((_) => _loadHistory());
  }

  void _clearHistory() async {
    await db.clearHistory(widget.userId);
    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bool isDark = themeProvider.isDarkMode;

    final Color bgColor = isDark ? Colors.black : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color cardColor = isDark ? Colors.grey[900]! : Colors.grey[100]!;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Historial de canciones", style: TextStyle(color: textColor)),
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: Icon(Icons.delete, color: isDark ? Colors.red[300] : Colors.red),
            onPressed: _clearHistory,
          ),
        ],
      ),
      body: history.isEmpty
          ? Center(
        child: Text(
          "No hay canciones en tu historial",
          style: TextStyle(color: textColor.withOpacity(0.7)),
        ),
      )
          : ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, index) {
          final song = history[index];
          return Card(
            color: cardColor,
            margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  song['thumbnail'],
                  width: 70,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                song['title'],
                style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                child: Icon(
                  Icons.play_circle_fill,
                  key: ValueKey(song['videoId']),
                  color: isDark ? Colors.white : Colors.deepPurple,
                  size: 30,
                ),
              ),
              onTap: () => _playSong(song),
            ),
          );
        },
      ),
    );
  }
}
