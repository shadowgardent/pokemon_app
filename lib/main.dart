import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokedexApp());
}

// ======================================================
// APP
// ======================================================
class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pokedex',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.redAccent,
      ),
      home: const PokemonListScreen(),
    );
  }
}

// ======================================================
// LIST SCREEN
// ======================================================
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  final ScrollController _scrollController = ScrollController();

  List<dynamic> pokemonList = [];
  bool isLoading = false;
  bool isGrid = false;

  int limit = 20;
  int offset = 0;

  String selectedType = 'all';

  final List<String> types = [
    'all',
    'fire',
    'water',
    'grass',
    'electric',
    'ice',
    'fighting',
    'poison',
    'ground',
    'flying',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'dark',
    'steel',
    'fairy',
  ];

  @override
  void initState() {
    super.initState();
    fetchPokemon();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          selectedType == 'all') {
        fetchPokemon();
      }
    });
  }

  // ======================================================
  // HELPERS
  // ======================================================
  int getPokemonIdFromUrl(String url) {
    final uri = Uri.parse(url);
    return int.parse(uri.pathSegments
        .where((e) => e.isNotEmpty)
        .last);
  }

  String imageUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

  // ======================================================
  // API
  // ======================================================
  Future<void> fetchPokemon() async {
    setState(() => isLoading = true);

    final url = Uri.parse(
        'https://pokeapi.co/api/v2/pokemon?limit=$limit&offset=$offset');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        pokemonList.addAll(data['results']);
        offset += limit;
        isLoading = false;
      });
    }
  }

  Future<void> fetchPokemonByType(String type) async {
    setState(() => isLoading = true);

    if (type == 'all') {
      pokemonList.clear();
      offset = 0;
      fetchPokemon();
      return;
    }

    final url = Uri.parse('https://pokeapi.co/api/v2/type/$type');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        pokemonList =
            (data['pokemon'] as List).map((e) => e['pokemon']).toList();
        isLoading = false;
      });
    }
  }

  // ======================================================
  // UI
  // ======================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('POKEDEX'),
        actions: [
          DropdownButton<String>(
            value: selectedType,
            underline: const SizedBox(),
            icon: const Icon(Icons.filter_alt),
            items: types
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(t.toUpperCase()),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              selectedType = value;
              fetchPokemonByType(value);
            },
          ),
          IconButton(
            icon: Icon(isGrid ? Icons.list : Icons.grid_view),
            onPressed: () => setState(() => isGrid = !isGrid),
          ),
        ],
      ),
      body: isGrid ? buildGrid() : buildList(),
    );
  }

  Widget buildList() {
    return ListView.builder(
      controller: _scrollController,
      itemCount: pokemonList.length + (isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= pokemonList.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final pokemon = pokemonList[index];
        final int id = getPokemonIdFromUrl(pokemon['url']);

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: Hero(
              tag: id,
              child: Image.network(imageUrl(id), width: 60),
            ),
            title: Text(
              pokemon['name'].toString().toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('#${id.toString().padLeft(3, '0')}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PokemonDetailScreen(id: id),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget buildGrid() {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: pokemonList.length,
      itemBuilder: (context, index) {
        final pokemon = pokemonList[index];
        final int id = getPokemonIdFromUrl(pokemon['url']);

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PokemonDetailScreen(id: id),
              ),
            );
          },
          child: Card(
            elevation: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: id,
                  child: Image.network(imageUrl(id), height: 100),
                ),
                const SizedBox(height: 8),
                Text(
                  pokemon['name'].toString().toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('#${id.toString().padLeft(3, '0')}'),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================================================
// DETAIL SCREEN
// ======================================================
class PokemonDetailScreen extends StatefulWidget {
  final int id;
  const PokemonDetailScreen({super.key, required this.id});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Map<String, dynamic>? detail;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final url =
        Uri.parse('https://pokeapi.co/api/v2/pokemon/${widget.id}');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() => detail = jsonDecode(response.body));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (detail == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(detail!['name'].toString().toUpperCase()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Hero(
              tag: widget.id,
              child: Image.network(
                detail!['sprites']['other']['official-artwork']
                    ['front_default'],
                height: 250,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '#${widget.id.toString().padLeft(3, '0')}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: (detail!['types'] as List)
                  .map(
                    (t) => Chip(
                      label: Text(
                        t['type']['name'].toString().toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.redAccent,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'BASE STATS',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    ...(detail!['stats'] as List).map((s) {
                      return Row(
                        children: [
                          SizedBox(
                            width: 90,
                            child: Text(
                              s['stat']['name']
                                  .toString()
                                  .toUpperCase(),
                            ),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: s['base_stat'] / 200,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${s['base_stat']}'),
                        ],
                      );
                    }).toList(),
                    const Divider(),
                    Text(
                      'Height: ${detail!['height'] / 10} m   '
                      'Weight: ${detail!['weight'] / 10} kg',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
