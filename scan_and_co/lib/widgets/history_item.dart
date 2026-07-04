import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/scan_record.dart';
import '../utils/theme.dart';

/// Élément de liste pour l'écran d'historique.
class HistoryItem extends StatelessWidget {
  const HistoryItem({
    super.key,
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  final ScanRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd/MM/yyyy · HH:mm');
    final isQr = record.type == ScanType.qr;
    final icon = isQr ? Icons.qr_code_2 : Icons.barcode_reader;
    final color = isQr ? AppTheme.accent : AppTheme.primary;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isQr
                          ? (record.productName ?? 'QR Code scanné')
                          : (record.productName ?? record.code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${record.type.label} · ${formatter.format(record.scannedAt.toLocal())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (!isQr && record.brand != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        record.brand!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                color: AppTheme.textSecondary,
                onPressed: onDelete,
                tooltip: 'Supprimer',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
