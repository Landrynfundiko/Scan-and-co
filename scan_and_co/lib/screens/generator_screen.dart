import 'package:flutter/material.dart';
import '../models/qr_config.dart';
import '../utils/theme.dart';
import '../widgets/qr_color_picker.dart';
import 'qr_preview_screen.dart';

/// Écran de génération de QR codes personnalisés.
///
/// L'utilisateur choisit le type (URL, Texte, Wi-Fi, Email, etc.),
/// saisit le contenu, sélectionne une palette de couleurs, puis
/// prévisualise et exporte le QR code.
class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  QrContentType _selectedType = QrContentType.url;
  QrColorPreset _selectedPreset = QrColorPreset.defaults.first;

  final _urlCtrl = TextEditingController();
  final _textCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _smsCtrl = TextEditingController();
  final _ssidCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _wifiAuth = 'WPA';
  bool _wifiHidden = false;

  @override
  void dispose() {
    _urlCtrl.dispose();
    _textCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _smsCtrl.dispose();
    _ssidCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String _buildPayload() {
    switch (_selectedType) {
      case QrContentType.url:
        return _urlCtrl.text;
      case QrContentType.text:
        return _textCtrl.text;
      case QrContentType.email:
        return _emailCtrl.text;
      case QrContentType.phone:
        return _phoneCtrl.text;
      case QrContentType.sms:
        return _smsCtrl.text;
      case QrContentType.wifi:
        return '${_ssidCtrl.text}|${_passwordCtrl.text}|T:$_wifiAuth|${_wifiHidden ? 'true' : 'false'}';
    }
  }

  bool get _canGenerate {
    final payload = _buildPayload();
    switch (_selectedType) {
      case QrContentType.url:
        return payload.trim().isNotEmpty;
      case QrContentType.text:
        return payload.trim().isNotEmpty;
      case QrContentType.email:
        return payload.contains('@');
      case QrContentType.phone:
      case QrContentType.sms:
        return payload.trim().isNotEmpty;
      case QrContentType.wifi:
        return _ssidCtrl.text.trim().isNotEmpty;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Générateur QR')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            _buildTypeSelector(),
            const SizedBox(height: 20),
            _buildFormForType(),
            const SizedBox(height: 24),
            _buildColorSection(),
            const SizedBox(height: 24),
            _buildPreviewButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: QrContentType.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final type = QrContentType.values[index];
          final isSelected = type == _selectedType;
          final icon = _iconFor(type);
          return GestureDetector(
            onTap: () => setState(() => _selectedType = type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : AppTheme.divider,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon,
                      color: isSelected ? Colors.white : AppTheme.primary,
                      size: 22),
                  const SizedBox(height: 4),
                  Text(
                    type.label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormForType() {
    switch (_selectedType) {
      case QrContentType.url:
        return _buildField(
          controller: _urlCtrl,
          label: 'URL',
          hint: 'exemple.com ou https://exemple.com',
          icon: Icons.link,
          onChanged: (_) => setState(() {}),
        );
      case QrContentType.text:
        return _buildField(
          controller: _textCtrl,
          label: 'Texte',
          hint: 'Entrez le texte à encoder',
          icon: Icons.text_fields,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
        );
      case QrContentType.email:
        return _buildField(
          controller: _emailCtrl,
          label: 'Adresse email',
          hint: 'contact@exemple.com',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => setState(() {}),
        );
      case QrContentType.phone:
        return _buildField(
          controller: _phoneCtrl,
          label: 'Numéro de téléphone',
          hint: '+33 6 12 34 56 78',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        );
      case QrContentType.sms:
        return _buildField(
          controller: _smsCtrl,
          label: 'Numéro SMS',
          hint: '+33 6 12 34 56 78',
          icon: Icons.sms,
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        );
      case QrContentType.wifi:
        return Column(
          children: [
            _buildField(
              controller: _ssidCtrl,
              label: 'Nom du réseau (SSID)',
              hint: 'MonWifi',
              icon: Icons.wifi,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _passwordCtrl,
              label: 'Mot de passe',
              hint: '••••••••',
              icon: Icons.lock,
              obscure: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _wifiAuth,
                    decoration: const InputDecoration(
                      labelText: 'Sécurité',
                      prefixIcon: Icon(Icons.security),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'WPA', child: Text('WPA/WPA2')),
                      DropdownMenuItem(value: 'WEP', child: Text('WEP')),
                      DropdownMenuItem(value: 'nopass', child: Text('Ouvert')),
                    ],
                    onChanged: (v) => setState(() => _wifiAuth = v ?? 'WPA'),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: CheckboxListTile(
                    value: _wifiHidden,
                    onChanged: (v) =>
                        setState(() => _wifiHidden = v ?? false),
                    title: const Text('Réseau masqué',
                        style: TextStyle(fontSize: 13)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      keyboardType: keyboardType,
      obscureText: obscure,
      maxLines: obscure ? 1 : maxLines,
      onChanged: onChanged,
    );
  }

  Widget _buildColorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Palette de couleurs',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text(
          'Choisissez le style visuel de votre QR code.',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 12),
        QrColorPicker(
          selected: _selectedPreset,
          onSelected: (preset) => setState(() => _selectedPreset = preset),
        ),
      ],
    );
  }

  Widget _buildPreviewButton() {
    return ElevatedButton.icon(
      onPressed: _canGenerate ? _showPreview : null,
      icon: const Icon(Icons.visibility, size: 18),
      label: const Text('Prévisualiser le QR code'),
    );
  }

  void _showPreview() {
    final config = QrConfig(
      type: _selectedType,
      data: _buildPayload(),
      foregroundColor: _selectedPreset.foreground,
      backgroundColor: _selectedPreset.background,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QrPreviewScreen(config: config),
      ),
    );
  }

  IconData _iconFor(QrContentType type) {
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
