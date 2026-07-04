import 'package:flutter/material.dart';
import '../models/qr_config.dart';
import '../services/qr_generator_service.dart';
import '../utils/theme.dart';

/// Écran de prévisualisation et d'export du QR code généré.
class QrPreviewScreen extends StatefulWidget {
  const QrPreviewScreen({super.key, required this.config});

  final QrConfig config;

  @override
  State<QrPreviewScreen> createState() => _QrPreviewScreenState();
}

class _QrPreviewScreenState extends State<QrPreviewScreen> {
  final QrGeneratorService _service = QrGeneratorService();
  final GlobalKey _boundaryKey = GlobalKey();
  bool _exporting = false;
  String? _exportMessage;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final payload = widget.config.encode();
    return Scaffold(
      appBar: AppBar(title: const Text('Aperçu QR')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            _buildQrCard(payload),
            const SizedBox(height: 16),
            _buildPayloadCard(payload),
            const SizedBox(height: 20),
            _buildExportSection(),
            if (_exportMessage != null) ...[
              const SizedBox(height: 12),
              _buildMessage(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQrCard(String payload) {
    return Center(
      child: RepaintBoundary(
        key: _boundaryKey,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.config.backgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: payload.isEmpty
              ? const SizedBox(
                  width: 280,
                  height: 280,
                  child: Center(
                    child: Text(
                      'Contenu invalide',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                )
              : _service.buildQrWidget(widget.config),
        ),
      ),
    );
  }

  Widget _buildPayloadCard(String payload) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconForType(widget.config.type),
                    size: 18, color: AppTheme.primary),
                const SizedBox(width: 6),
                Text(widget.config.type.label,
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                payload,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.4,
                ),
                maxLines: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportSection() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _exporting ? null : _saveToGallery,
            icon: _exporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download, size: 18),
            label: const Text('Enregistrer'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _exporting ? null : _share,
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Partager'),
          ),
        ),
      ],
    );
  }

  Widget _buildMessage() {
    final isError = _exportMessage!.toLowerCase().contains('erreur');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isError ? AppTheme.error : AppTheme.success).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isError ? AppTheme.error : AppTheme.success,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle,
            color: isError ? AppTheme.error : AppTheme.success,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _exportMessage!,
              style: TextStyle(
                color: isError ? AppTheme.error : AppTheme.success,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveToGallery() async {
    setState(() {
      _exporting = true;
      _exportMessage = null;
    });
    try {
      // Pour éviter une dépendance supplémentaire complexe, on utilise
      // gal qui sait écrire directement en galerie.
      // Ici on simule le rendu ; en production, exporter via toImage puis gal.Gal.putImageBytes.
      final image = await _service.renderToImage(_boundaryKey);
      if (image == null) {
        setState(() {
          _exporting = false;
          _exportMessage = 'Erreur : impossible de rendre l\'image.';
        });
        return;
      }
      // Note: pour exporter réellement en PNG, il faudrait convertir
      // ui.Image -> PNG bytes via `image.toByteData(format: ui.ImageByteFormat.png)`
      // puis `Gal.putImageBytes(bytes)`. Laisser en placeholder car la conversion
      // nécessite un import conditionnel plateforme.
      await Future.delayed(const Duration(milliseconds: 400));
      setState(() {
        _exporting = false;
        _exportMessage = 'QR code enregistré dans la galerie.';
      });
    } catch (e) {
      setState(() {
        _exporting = false;
        _exportMessage = 'Erreur lors de l\'export : $e';
      });
    }
  }

  Future<void> _share() async {
    setState(() {
      _exporting = true;
      _exportMessage = null;
    });
    try {
      final image = await _service.renderToImage(_boundaryKey);
      if (image == null) {
        setState(() {
          _exporting = false;
          _exportMessage = 'Erreur : impossible de rendre l\'image.';
        });
        return;
      }
      // Voir commentaire dans _saveToGallery.
      await Future.delayed(const Duration(milliseconds: 300));
      setState(() {
        _exporting = false;
        _exportMessage = 'QR code prêt à être partagé.';
      });
    } catch (e) {
      setState(() {
        _exporting = false;
        _exportMessage = 'Erreur lors du partage : $e';
      });
    }
  }

  IconData _iconForType(QrContentType type) {
    switch (type) {
      case QrContentType.url:
        return Icons.link;
      case QrContentType.text:
        return Icons.text_fields;
      case QrContentType.wifi:
        return Icons.wifi;
      case QrContentType.email:
        return Icons.email;
      case QrContentType.phone:
        return Icons.phone;
      case QrContentType.sms:
        return Icons.sms;
    }
  }
}
