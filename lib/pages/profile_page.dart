import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  final String username;
  const ProfilePage({Key? key, required this.username}) : super(key: key);

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bool isDark = themeProvider.isDarkMode;

    final Color bgColor = isDark ? Colors.black : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color cardColor = isDark ? Colors.grey[900]! : Colors.grey[200]!;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "Tu perfil",
          style: TextStyle(color: textColor),
        ),
        backgroundColor: bgColor,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[400],
                child: Icon(Icons.person, size: 60, color: textColor),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                "Hola, $username",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // ⚙️ Configuración
            ListTile(
              leading: Icon(Icons.settings, color: textColor),
              title: Text("Configuración", style: TextStyle(color: textColor)),
              tileColor: cardColor,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      backgroundColor: bgColor,
                      title: Text("Configuración de tema",
                          style: TextStyle(color: textColor)),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<bool>(
                            title: Text("Modo Claro", style: TextStyle(color: textColor)),
                            value: false,
                            groupValue: themeProvider.isDarkMode,
                            activeColor: Colors.deepPurple,
                            onChanged: (value) {
                              themeProvider.setTheme(false);
                              Navigator.pop(context);
                            },
                          ),
                          RadioListTile<bool>(
                            title: Text("Modo Oscuro", style: TextStyle(color: textColor)),
                            value: true,
                            groupValue: themeProvider.isDarkMode,
                            activeColor: Colors.deepPurple,
                            onChanged: (value) {
                              themeProvider.setTheme(true);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            Divider(color: isDark ? Colors.grey : Colors.black),

            // ℹ️ Acerca de
            ListTile(
              leading: Icon(Icons.info, color: textColor),
              title: Text("Acerca de Beatify", style: TextStyle(color: textColor)),
              tileColor: cardColor,
              onTap: () {},
            ),
            Divider(color: isDark ? Colors.grey : Colors.black),

            // 🔴 Cerrar sesión
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Cerrar sesión", style: TextStyle(color: Colors.red)),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }
}

