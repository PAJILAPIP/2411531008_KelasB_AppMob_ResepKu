import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/services/recipe_service.dart';

void main() {
  group('Recipe.fromJson', () {
    test('membaca rating 5 (int) sebagai 5.0 (double)', () {
      final recipe = Recipe.fromJson({
        'id': 1,
        'name': 'Nasi Goreng',
        'rating': 5, // int, bukan double
      });

      expect(recipe.rating, 5.0);
      expect(recipe.rating, isA<double>());
    });

    test('memberi nilai bawaan untuk field yang tidak ada', () {
      final recipe = Recipe.fromJson({'id': 2, 'name': 'Soto'});

      expect(recipe.cuisine, '-');
      expect(recipe.difficulty, '-');
      expect(recipe.prepTimeMinutes, 0);
      expect(recipe.cookTimeMinutes, 0);
      expect(recipe.servings, 1);
      expect(recipe.caloriesPerServing, 0);
      expect(recipe.rating, 0.0);
      expect(recipe.image, '');
      expect(recipe.ingredients, isEmpty);
      expect(recipe.instructions, isEmpty);
    });
  });
  group('RecipeService.fetchRecipes', () {
    test('mengembalikan List<Recipe> dari respons palsu', () async {
      // MockClient menggantikan http.Client, sehingga tanpa internet
      final client = MockClient((request) async {
        expect(request.url.path, '/recipes');
        return http.Response(
          jsonEncode({
            'recipes': [
              {'id': 1, 'name': 'Pizza', 'rating': 4.6},
              {'id': 2, 'name': 'Stir-Fry', 'rating': 5},
            ],
            'total': 2,
            'skip': 0,
            'limit': 50,
          }),
          200,
        );
      });
      final service = RecipeService(client: client);

      final recipes = await service.fetchRecipes();

      expect(recipes, hasLength(2));
      expect(recipes.first.name, 'Pizza');
      expect(recipes.last.rating, 5.0);
    });

    test('melempar RecipeServiceException jika status 404', () async {
      final client = MockClient(
        (request) async => http.Response('Not Found', 404),
      );
      final service = RecipeService(client: client);

      expect(service.fetchRecipes(), throwsA(isA<RecipeServiceException>()));
    });
  });
}
