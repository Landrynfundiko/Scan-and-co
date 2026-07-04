import 'package:flutter/material.dart';
import '../models/scan_record.dart';
import '../services/history_service.dart';
import '../utils/theme.dart';
import '../widgets/history_item.dart';
import 'scanner_screen.dart';

/// Écran listant tous les scans enregistrés, avec recherche et filtres.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.historyService});

  final HistoryService historyService;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ScanRecord> _items = [];
  ScanType? _filter;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _items = widget.historyService.getAll();
    });
  }

  List<ScanRecord> get _filtered {
    return _items.where((r) {
      if (_filter != null && r.type != _filter) return false;
      if (_search.isEmpty) return true;
      final haystack = [
        r.code,
        r.productName ?? '',
        r.brand ?? '',
      ].join(' ').toLowerCase();
      return haystack.contains(_search.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _confirmClear,
              tooltip: 'Tout effacer',
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildFilterChips(),
            Expanded(
              child: _filtered.isEmpty
                  ? _buildEmpty()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      itemCount: _filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final record = _filtered[index];
                        return HistoryItem(
                          record: record,
                          onTap: () => _openRecord(record),
                          onDelete: () => _deleteRecord(record),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        decoration: const InputDecoration(
          hintText: 'Rechercher un produit, une marque, un code...',
          prefixIcon: Icon(Icons.search),
          suffixIcon: Icon(Icons.filter_list, color: AppTheme.textSecondary),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildChip('Tous', null),
          const SizedBox(width: 8),
          _buildChip('Codes-barres', ScanType.barcode),
          const SizedBox(width: 8),
          _buildChip('QR Codes', ScanType.qr),
        ],
      ),
    );
  }

  Widget _buildChip(String label, ScanType? type) {
    final isSelected = _filter == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = isSelected ? null : type),
      selectedColor: AppTheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 64,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun scan dans l\'historique',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Vos scans apparaîtront ici, triés par date.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _openRecord(ScanRecord record) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScannerScreen(
          historyService: widget.historyService,
          initialRecord: record,
        ),
      ),
    );
    _refresh();
  }

  Future<void> _deleteRecord(ScanRecord record) async {
    await widget.historyService.delete(record.id);
    _refresh();
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Effacer tout l\'historique ?'),
        content: const Text(
          'Cette action supprimera définitivement tous les scans enregistrés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.historyService.clear();
      _refresh();
    }
  }
}
