import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/scan_record.dart';
import '../services/history_service.dart';
import '../services/open_food_facts_service.dart';
import '../utils/theme.dart';
import 'product_detail_screen.dart';

/// Écran de scan utilisant la caméra via mobile_scanner.
///
/// Peut être ouvert directement (scan live) ou avec un [initialRecord]
/// pour consultation d'un scan déjà sauvegardé.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({
    super.key,
    required this.historyService,
    this.initialRecord,
  });

  final HistoryService historyService;
  final ScanRecord? initialRecord;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  late final MobileScannerController _controller;
  final OpenFoodFactsService _offService = OpenFoodFactsService();

  bool _isProcessing = false;
  bool _torchOn = false;
  ScanRecord? _currentRecord;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );

    if (widget.initialRecord != null) {
      _currentRecord = widget.initialRecord;
    } else {
      _startCamera();
    }
  }

  Future<void> _startCamera() async {
    try {
      await _controller.start();
      setState(() => _errorMessage = null);
    } catch (e) {
      setState(() => _errorMessage =
          'Impossible d\'accéder à la caméra. Vérifiez les permissions.');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _offService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialRecord != null
            ? 'Détail du scan'
            : 'Scanner un code'),
        actions: [
          if (_currentRecord == null && widget.initialRecord == null) ...[
            IconButton(
              icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
              onPressed: _toggleTorch,
            ),
            IconButton(
              icon: const Icon(Icons.cameraswitch),
              onPressed: _switchCamera,
            ),
          ],
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Consultation d'un scan existant
    if (_currentRecord != null) {
      return ProductDetailView(
        record: _currentRecord!,
        offService: _offService,
        onRescan: () {
          setState(() {
            _currentRecord = null;
            _errorMessage = null;
          });
          _startCamera();
        },
        onDelete: _currentRecord!.type == ScanType.barcode
            ? null
            : () async {
                await widget.historyService.delete(_currentRecord!.id);
                if (mounted) Navigator.pop(context);
              },
      );
    }

    // Mode scan live
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
        ),
        _buildOverlay(),
        if (_isProcessing) _buildProcessing(),
        if (_errorMessage != null) _buildError(),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildOverlay() {
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        Colors.black.withOpacity(0.4),
        BlendMode.srcOut,
      ),
      child: Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: Container(
              color: Colors.transparent,
            ),
          ),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessing() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Recherche du produit...'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Positioned(
      top: 24,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.95),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 18),
              onPressed: () => setState(() => _errorMessage = null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black87],
          ),
        ),
        child: const Text(
          'Placez le code-barres ou QR code dans le cadre',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }

  // Handlers
  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final raw = barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    final isBarcode = _isBarcodeFormat(barcodes.first.format);
    final ScanRecord record;
    if (isBarcode) {
      // Lookup Open Food Facts
      final product = await _offService.fetchProduct(raw);
      record = ScanRecord.fromBarcode(raw, product: product);
    } else {
      record = ScanRecord.fromQr(raw);
    }

    await widget.historyService.add(record);

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _currentRecord = record;
    });
  }

  bool _isBarcodeFormat(BarcodeFormat format) {
    switch (format) {
      case BarcodeFormat.ean13:
      case BarcodeFormat.ean8:
      case BarcodeFormat.upcA:
      case BarcodeFormat.upcE:
        return true;
      default:
        return false;
    }
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    setState(() => _torchOn = !_torchOn);
  }

  Future<void> _switchCamera() async {
    await _controller.switchCamera();
  }
}
