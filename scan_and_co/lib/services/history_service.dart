import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_record.dart';

/// Service de persistance de l'historique des scans via SharedPreferences.
///
/// L'historique est stocké comme une liste JSON sous une clé unique.
class HistoryService {
  HistoryService(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'scan_and_co.history.v1';

  /// Récupère tous les scans triés du plus récent au plus ancien.
  List<ScanRecord> getAll() {
    final raw = _prefs.getStringList(_key) ?? [];
    return raw
        .map((s) {
          try {
            return ScanRecord.fromJsonString(s);
          } catch (_) {
            return null;
          }
        })
        .whereType<ScanRecord>()
        .toList()
      ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
  }

  /// Ajoute un scan à l'historique (sans doublons récents : même code < 5 min).
  Future<void> add(ScanRecord record) async {
    final items = getAll();
    final existsRecent = items.any((r) =>
        r.code == record.code &&
        record.scannedAt.difference(r.scannedAt).inMinutes.abs() < 5);
    if (existsRecent) return;

    items.insert(0, record);
    await _save(items);
  }

  /// Met à jour un enregistrement existant (par id).
  Future<void> update(ScanRecord record) async {
    final items = getAll();
    final idx = items.indexWhere((r) => r.id == record.id);
    if (idx == -1) return;
    items[idx] = record;
    await _save(items);
  }

  /// Supprime un scan par son id.
  Future<void> delete(String id) async {
    final items = getAll().where((r) => r.id != id).toList();
    await _save(items);
  }

  /// Vide tout l'historique.
  Future<void> clear() async {
    await _prefs.remove(_key);
  }

  Future<void> _save(List<ScanRecord> items) async {
    final raw = items.map((r) => r.toJsonString()).toList();
    await _prefs.setStringList(_key, raw);
  }
}
