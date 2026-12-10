import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:proyek_candiii/data/candi_data.dart';
import 'package:proyek_candiii/providers/favorite_provider.dart';
import 'package:proyek_candiii/screens/detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _loadSignInStatus();
  }

  Future<void> _loadSignInStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (!mounted) return;
    setState(() {
      _isSignedIn = signedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>();
    final favoriteCandis = candiList
        .where((candi) => favorites.isFavorite(candi.name))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Candi Favorit')),
      body: !_isSignedIn
          ? Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/signin'),
                child: const Text('Sign In untuk melihat favorit'),
              ),
            )
          : favoriteCandis.isEmpty
          ? const Center(child: Text('Belum ada candi favorit'))
          : ListView.builder(
              itemCount: favoriteCandis.length,
              itemBuilder: (context, index) {
                final candi = favoriteCandis[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(candi: candi),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          width: 100,
                          height: 100,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              candi.imageAsset,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                candi.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(candi.location),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
