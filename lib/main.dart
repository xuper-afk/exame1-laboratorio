// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/movies_provider.dart';
import 'models/movie.dart';

void main() {
  runApp(const ProviderScope(child: CineApp()));
}

// — Raíz de la aplicación
class CineApp extends StatelessWidget {
  const CineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineApp Cusco',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}

// — Pantalla principal
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moviesAsync = ref.watch(movieListProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('🎬 CineApp Cusco'),
        backgroundColor: cs.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(movieListProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(cs),
          Expanded(
            child: moviesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator()),
              error: (err, _) => _buildError(err),
              data: (movies) =>
                  _buildLayout(movies, context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Buscar película...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: cs.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (v) =>
            ref.read(searchQueryProvider.notifier).update(v),
      ),
    );
  }

  Widget _buildError(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64,
              color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 16),
          Text('Error: $error',
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () =>
                ref.read(movieListProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildLayout(List<Movie> movies, BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // BUG 5 CORREGIDO: Widgets intercambiados correctamente
        if (constraints.maxWidth > 600) {
          // Pantalla GRANDE (tablet/web) -> GRID (múltiples columnas)
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: movies.length,
            itemBuilder: (ctx, i) =>
                MovieCard(movie: movies[i]),
          );
        } else {
          // Pantalla PEQUEÑA (móvil) -> LISTA (una columna)
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: movies.length,
            itemBuilder: (ctx, i) =>
                MovieCard(movie: movies[i]),
          );
        }
      },
    );
  }
}

// ── Tarjeta de película ───────────────────────────────────
class MovieCard extends StatelessWidget {
  final Movie movie;
  const MovieCard({super.key, required this.movie});

  String _category(double v) => switch (v) {
    >= 8.0 => '⭐⭐⭐ Obra Maestra',
    >= 6.0 => '⭐⭐ Recomendada',
    >= 4.0 => '⭐ Pasable',
    _ => '💀 Evítala',
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              color: Colors.grey[300],
              child: Center(
                child: Text(
                  '🎬 ${movie.title[0]}',
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '⭐ ${movie.voteAverage.toStringAsFixed(1)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    _category(movie.voteAverage),
                    style: const TextStyle(fontSize: 10),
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