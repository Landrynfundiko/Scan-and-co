import 'package:flutter/material.dart';
import '../models/scan_record.dart';
import '../services/history_service.dart';
import '../utils/theme.dart';
import '../widgets/product_card.dart';
import 'scanner_screen.dart';
import 'generator_screen.dart';
import 'history_screen.dart';

/// Écran d'accueil avec actions rapides et historique récent.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.historyService,
  });

  final HistoryService historyService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ScanRecord> _recent = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _recent = widget.historyService.getAll().take(5).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildHeroCard(),
              const SizedBox(height: 20),
              _buildActionGrid(),
              const SizedBox(height: 28),
              _buildRecentSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.qr_code_scanner, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour 👋',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Scan & Co',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.history),
          onPressed: () => _navigateToHistory(),
        ),
      ],
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Scannez. Générez. Mémorisez.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Un outil unique pour scanner vos codes-barres et créer des QR codes personnalisés.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _navigateToScanner,
                  icon: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Scanner'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _navigateToGenerator,
                  icon: const Icon(Icons.qr_code_2, size: 18),
                  label: const Text('Générer'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid() {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.barcode_reader,
            label: 'Code-barres',
            description: 'Lookup Open Food Facts',
            color: AppTheme.primary,
            onTap: _navigateToScanner,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.qr_code_2,
            label: 'QR Code',
            description: 'URL, Texte, Wi-Fi',
            color: AppTheme.accent,
            onTap: _navigateToGenerator,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.history,
            label: 'Historique',
            description: '${_recent.length} récents',
            color: AppTheme.success,
            onTap: _navigateToHistory,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Scans récents',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_recent.isNotEmpty)
              TextButton(
                onPressed: _navigateToHistory,
                child: const Text('Tout voir'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_recent.isEmpty)
          _buildEmptyState()
        else
          ..._recent.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ProductCard(
                  record: r,
                  onTap: () => _openRecord(r),
                ),
              )),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.divider,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.qr_code_scanner_rounded,
            size: 56,
            color: AppTheme.textSecondary.withOpacity(0.6),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucun scan pour le moment',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Lancez votre premier scan pour retrouver ici vos produits.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _navigateToScanner,
            icon: const Icon(Icons.camera_alt, size: 18),
            label: const Text('Démarrer un scan'),
          ),
        ],
      ),
    );
  }

  // Navigation
  void _navigateToScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScannerScreen(
          historyService: widget.historyService,
        ),
      ),
    );
    _refresh();
  }

  void _navigateToGenerator() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GeneratorScreen()),
    );
  }

  void _navigateToHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryScreen(
          historyService: widget.historyService,
        ),
      ),
    );
    _refresh();
  }

  void _openRecord(ScanRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScannerScreen(
          historyService: widget.historyService,
          initialRecord: record,
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
