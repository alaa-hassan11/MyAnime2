
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'anime.dart';
import 'anime_card.dart';
import 'anime_service.dart';
import 'api_exception.dart';
import 'auth_service.dart';
import 'favourites_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController =
      TextEditingController();

  final List<Anime> animes = [];
  final Set<String> favouriteIds = {};

  String? nextUrl;
  String? errorMessage;
  String searchText = '';

  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();

    debugPrint('Home: initState');

    _scrollController.addListener(_onScroll);

    _loadFavouriteIds();
    _loadFirstPage();
  }

  Future<void> _loadFavouriteIds() async {
    try {
      final ids = await FavouritesService.getIds();

      if (!mounted) return;

      setState(() {
        favouriteIds
          ..clear()
          ..addAll(ids);
      });
    } catch (e) {
      debugPrint('Failed to load favourite IDs: $e');
    }
  }

  Future<void> _toggleFavourite(String id) async {
    try {
      await FavouritesService.toggle(id);

      if (!mounted) return;

      setState(() {
        if (favouriteIds.contains(id)) {
          favouriteIds.remove(id);
        } else {
          favouriteIds.add(id);
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update favourites.'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    context.go('/login');
  }

  Future<void> _loadFirstPage() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      isLoadingMore = false;
      hasMore = true;
      nextUrl = null;
      animes.clear();
    });

    try {
      final page = await AnimeService.getAllData(
        searchText: searchText,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(page.animes);
        nextUrl = page.nextUrl;
        hasMore = nextUrl != null;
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

  Future<void> _loadNextPage() async {
    if (isLoading ||
        isLoadingMore ||
        !hasMore ||
        nextUrl == null) {
      return;
    }

    setState(() {
      isLoadingMore = true;
    });

    try {
      final page = await AnimeService.getAllData(
        nextUrl: nextUrl,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(page.animes);
        nextUrl = page.nextUrl;
        hasMore = nextUrl != null;
        isLoadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingMore = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _loadNextPage,
          ),
        ),
      );
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      _loadNextPage();
    }
  }

  void _search(String value) {
    searchText = value.trim();
    _loadFirstPage();
  }

  void _clearSearch() {
    _searchController.clear();
    searchText = '';
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.movie,
                    size: 45,
                    color: Colors.white,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'MyAnime',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () {
                Navigator.pop(context);
                context.go('/fav');
              },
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

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadFirstPage,
              child: isLoading && animes.isEmpty
                  ? ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 200),
                        Center(
                          child: CircularProgressIndicator(),
                        ),
                      ],
                    )
                  : errorMessage != null && animes.isEmpty
                      ? ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 150),
                            Center(
                              child: Column(
                                children: [
                                  Text(errorMessage!),
                                  ElevatedButton(
                                    onPressed: _loadFirstPage,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : animes.isEmpty
                          ? ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: [
                                const SizedBox(height: 150),
                                Center(
                                  child: Text(
                                    searchText.isNotEmpty
                                        ? 'No results for "$searchText"'
                                        : 'No anime found',
                                  ),
                                ),
                              ],
                            )
                          : CustomScrollView(
                              controller: _scrollController,
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.all(8),
                                  sliver: SliverGrid(
                                    delegate:
                                        SliverChildBuilderDelegate(
                                      (context, index) {
                                        final anime = animes[index];

                                        return AnimeCard(
                                          anime: anime,
                                          isFavourite:
                                              favouriteIds.contains(
                                            anime.id,
                                          ),
                                          onFavouritePressed: () {
                                            _toggleFavourite(
                                              anime.id,
                                            );
                                          },
                                        );
                                      },
                                      childCount: animes.length,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      childAspectRatio: 0.55,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                    ),
                                  ),
                                ),

                                if (isLoadingMore)
                                  const SliverToBoxAdapter(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Center(
                                        child:
                                            CircularProgressIndicator(),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
            ),
          ),
        ],
      ),
    );
  }
}
