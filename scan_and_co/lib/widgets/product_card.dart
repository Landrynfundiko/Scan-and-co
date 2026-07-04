import 'package:flutter/material.dart';
import '../models/scan_record.dart';
import '../utils/theme.dart';

/// Badge coloré affichant la note Nutri-Score (de A à E).
class NutriScoreBadge extends StatelessWidget {
  const NutriScoreBadge({super.key, required this.grade});

  final String? grade;

  @override
  Widget build(BuildContext context) {
    if (grade == null || grade!.isEmpty) {
      return const SizedBox.shrink();
    }
    final normalized = grade!.toLowerCase().substring(0, 1);
    final color = AppTheme.nutriscoreColors[normalized] ??
        AppTheme.textSecondary;
    final label = normalized.toUpperCase();
    final description =
        AppTheme.nutriscoreLabels[normalized] ?? 'Note nutritionnelle';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Nutri-Score $label',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: description,
            child: const Icon(
              Icons.info_outline,
              size: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte résumant les informations d'un produit scanné.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.record,
    this.onTap,
  });

  final ScanRecord record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: record.imageUrl != null && record.imageUrl!.isNotEmpty
                      ? Image.network(
                          record.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(),
                        )
                      : _placeholder(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.productName ?? 'Produit inconnu',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (record.brand != null && record.brand!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        record.brand!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        NutriScoreBadge(grade: record.nutriscore),
                        _CodeChip(code: record.code),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Icon(Icons.inventory_2_outlined,
          size: 32, color: AppTheme.textSecondary),
    );
  }
}

class _CodeChip extends StatelessWidget {
  const _CodeChip({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        code,
        style: const TextStyle(
          fontSize: 11,
          color: AppTheme.textSecondary,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
