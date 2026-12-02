
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'anime.dart';
import 'anime_card.dart';
import 'anime_service.dart';
import 'api_exception.dart';
import 'auth_service.dart';
import 'favourites_service.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> animes = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final ids = await FavouritesService.getIds();

      if (!mounted) return;

      if (ids.isEmpty) {
        setState(() {
          animes = [];
          isLoading = false;
        });
        return;
      }

      final result = await AnimeService.getFavourites(ids);

      if (!mounted) return;

      setState(() {
        animes = result;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
        isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(String id) async {
    try {
      await FavouritesService.remove(id);

      if (!mounted) return;

      setState(() {
        animes.removeWhere((anime) => anime.id == id);
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not remove favourite.'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'MyAnime',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => context.go('/home'),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage!),
                      ElevatedButton(
                        onPressed: _loadFavourites,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : animes.isEmpty
                  ? const Center(
                      child: Text('No favourites yet'),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFavourites,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: animes.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 0.55,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemBuilder: (context, index) {
                          final anime = animes[index];

                          return AnimeCard(
                            anime: anime,
                            isFavourite: true,
                            onFavouritePressed: () {
                              _removeFavourite(anime.id);
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}
