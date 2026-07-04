import 'package:flutter/material.dart';
import '../models/scan_record.dart';
import '../services/open_food_facts_service.dart';
import '../utils/theme.dart';
import '../widgets/product_card.dart';

/// Vue détaillée d'un produit scanné (résultat du scan).
///
/// Affiche les infos étendues d'Open Food Facts, ou le contenu
/// décodé d'un QR code si l'enregistrement est de type QR.
class ProductDetailView extends StatefulWidget {
  const ProductDetailView({
    super.key,
    required this.record,
    required this.offService,
    required this.onRescan,
    this.onDelete,
  });

  final ScanRecord record;
  final OpenFoodFactsService offService;
  final VoidCallback onRescan;
  final VoidCallback? onDelete;

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  bool _loading = false;
  ScanRecord? _record;
  String? _error;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    // Si produit inconnu mais barcode valide, retry lookup
    if (_record!.type == ScanType.barcode &&
        _record!.productName == null &&
        _record!.extras.isEmpty) {
      _retryLookup();
    }
  }

  Future<void> _retryLookup() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final product = await widget.offService.fetchProduct(_record!.code);
    if (product == null) {
      setState(() {
        _loading = false;
        _error = 'Produit introuvable dans la base Open Food Facts.';
      });
      return;
    }
    setState(() {
      _loading = false;
      _record = ScanRecord.fromBarcode(_record!.code, product: product);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rec = _record!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        if (rec.type == ScanType.barcode) ...[
          _buildBarcodeHeader(rec),
          const SizedBox(height: 20),
          if (_loading) _buildLoadingCard(),
          if (_error != null && !_loading) _buildErrorCard(),
          if (!_loading && _error == null) ...[
            _buildNutritionCard(rec),
            const SizedBox(height: 12),
            _buildInfoCard(rec),
            const SizedBox(height: 12),
            if (_hasNutriments(rec)) _buildNutrimentsCard(rec),
          ],
        ] else ...[
          _buildQrContentCard(rec),
        ],
      ],
    );
  }

  Widget _buildBarcodeHeader(ScanRecord rec) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rec.imageUrl != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                rec.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: const Icon(Icons.broken_image, size: 48),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          rec.productName ?? 'Produit inconnu',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (rec.brand != null && rec.brand!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(rec.brand!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              )),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            NutriScoreBadge(grade: rec.nutriscore),
            _infoChip('Code', rec.code),
            if (rec.extras['quantity'] != null)
              _infoChip('Quantité', rec.extras['quantity'].toString()),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Recherche des informations produit...'),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      color: const Color(0xFFFEF2F2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.error),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.search_off, color: AppTheme.error, size: 32),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.error),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _retryLookup,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionCard(ScanRecord rec) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.eco, size: 20, color: AppTheme.success),
                const SizedBox(width: 8),
                Text('Qualité nutritionnelle',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            if (rec.nutriscore != null)
              NutriScoreBadge(grade: rec.nutriscore)
            else
              const Text(
                'Nutri-Score non disponible pour ce produit.',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(ScanRecord rec) {
    final categories = rec.extras['categories'] as String?;
    final labels = rec.extras['labels'] as String?;
    final stores = rec.extras['stores'] as String?;
    final countries = rec.extras['countries'] as String?;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Informations produit',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (categories != null)
              _infoRow(Icons.category, 'Catégories', categories),
            if (labels != null) _infoRow(Icons.label, 'Labels', labels),
            if (stores != null)
              _infoRow(Icons.store, 'Distributeurs', stores),
            if (countries != null)
              _infoRow(Icons.public, 'Pays', countries),
            if (categories == null &&
                labels == null &&
                stores == null &&
                countries == null)
              const Text('Aucune information supplémentaire disponible.',
                  style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrimentsCard(ScanRecord rec) {
    final nutriments = rec.extras['nutriments'] as Map<String, dynamic>?;
    if (nutriments == null || nutriments.isEmpty) {
      return const SizedBox.shrink();
    }
    final entries = nutriments.entries.where((e) {
      final key = e.key.toLowerCase();
      return !key.endsWith('_100g') &&
          !key.endsWith('_serving') &&
          !key.endsWith('_value');
    }).take(6).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Valeurs nutritionnelles (pour 100g)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entries.map((e) {
                final label = _nutrimentLabel(e.key);
                final value = e.value.toString();
                return _infoChip(label, value);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasNutriments(ScanRecord rec) {
    final nutriments = rec.extras['nutriments'] as Map<String, dynamic>?;
    return nutriments != null && nutriments.isNotEmpty;
  }

  Widget _buildQrContentCard(ScanRecord rec) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.qr_code_2, color: AppTheme.accent),
                const SizedBox(width: 8),
                Text('Contenu du QR Code',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                rec.code,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Astuce : les liens URL sont cliquables depuis l\'application qui scannerait ce QR.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    )),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textSecondary,
              )),
          Text(value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }

  String _nutrimentLabel(String key) {
    final map = {
      'energy-kcal_100g': 'Énergie',
      'energy_100g': 'Énergie (kJ)',
      'fat_100g': 'Matières grasses',
      'saturated-fat_100g': 'Saturés',
      'carbohydrates_100g': 'Glucides',
      'sugars_100g': 'Sucres',
      'fiber_100g': 'Fibres',
      'proteins_100g': 'Protéines',
      'salt_100g': 'Sel',
      'sodium_100g': 'Sodium',
    };
    return map[key] ?? key.replaceAll('_', ' ');
  }

  // Bottom actions
  Widget buildBottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: widget.onRescan,
                icon: const Icon(Icons.camera_alt, size: 18),
                label: const Text('Nouveau scan'),
              ),
            ),
            if (widget.onDelete != null) ...[
              const SizedBox(width: 8),
              IconButton.outlined(
                onPressed: widget.onDelete,
                icon: const Icon(Icons.delete_outline),
                color: AppTheme.error,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wrapper public pour inclure la bottom bar dans le Scaffold parent.
class ProductDetailViewWithActions extends StatelessWidget {
  const ProductDetailViewWithActions({
    super.key,
    required this.record,
    required this.offService,
    required this.onRescan,
    this.onDelete,
  });

  final ScanRecord record;
  final OpenFoodFactsService offService;
  final VoidCallback onRescan;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return ProductDetailView(
      record: record,
      offService: offService,
      onRescan: onRescan,
      onDelete: onDelete,
    );
  }
}
