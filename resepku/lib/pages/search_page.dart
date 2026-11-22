import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/error_view.dart';
import 'package:resepku/widgets/recipe_tile.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  Future<List<Recipe>>? _resultsFuture; // null sebelum user mencari
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    final keyword = query.trim();
    if (keyword.isEmpty) return;

    // Future baru dibuat di dalam setState saat user menekan Enter
    setState(() {
      _query = keyword;
      _resultsFuture = context.read<RecipeService>().searchRecipes(keyword);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Cari resep, misalnya pasta',
            border: InputBorder.none,
          ),
          onSubmitted: _search,
        ),
      ),
      body: _resultsFuture == null
          ? const Center(child: Text('Ketik kata kunci lalu tekan Enter.'))
          : FutureBuilder<List<Recipe>>(
              future: _resultsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'Gagal mencari resep.\n${snapshot.error}',
                    onRetry: () => _search(_query),
                  );
                }
                final results = snapshot.data ?? [];
                if (results.isEmpty) {
                  return Center(
                    child: Text('Tidak ada resep untuk "$_query".'),
                  );
                }
                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) =>
                      RecipeTile(recipe: results[index]),
                );
              },
            ),
    );
  }
}
