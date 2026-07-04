import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service d'accès à l'API publique Open Food Facts.
///
/// Documentation: https://world.openfoodfacts.org/data
/// Endpoint utilisé: https://world.openfoodfacts.org/api/v2/product/{barcode}.json
class OpenFoodFactsService {
  OpenFoodFactsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';

  /// Récupère les informations d'un produit via son code-barres (EAN/UPC).
  ///
  /// Retourne `null` si le produit est introuvable ou en cas d'erreur réseau.
  Future<Map<String, dynamic>?> fetchProduct(String barcode) async {
    final cleaned = barcode.trim();
    if (cleaned.isEmpty) return null;

    final fields = [
      'product_name',
      'product_name_fr',
      'brands',
      'image_front_small_url',
      'image_url',
      'nutriscore_grade',
      'nutriments',
      'quantity',
      'categories',
      'ingredients_text',
      'allergens',
      'labels',
      'stores',
      'countries',
    ].join(',');

    final uri = Uri.parse('$_baseUrl/$cleaned.json?fields=$fields');

    try {
      final response = await _client.get(
        uri,
        headers: {
          'User-Agent': 'ScanAndCo/1.0 (Flutter)',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final status = body['status'] ?? 0;
      if (status != 1) return null;
      return body['product'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  void close() => _client.close();
}
