import 'package:flutter/material.dart';

/// Types de contenu qu'on peut encoder dans un QR code.
enum QrContentType { url, text, wifi, email, phone, sms }

extension QrContentTypeX on QrContentType {
  String get label {
    switch (this) {
      case QrContentType.url:
        return 'URL';
      case QrContentType.text:
        return 'Texte';
      case QrContentType.wifi:
        return 'Wi-Fi';
      case QrContentType.email:
        return 'Email';
      case QrContentType.phone:
        return 'Téléphone';
      case QrContentType.sms:
        return 'SMS';
    }
  }

  String get name => toString().split('.').last;

  static QrContentType fromName(String name) {
    return QrContentType.values.firstWhere(
      (e) => e.name == name,
      orElse: () => QrContentType.text,
    );
  }
}

/// Configuration de génération d'un QR code (contenu + style visuel).
class QrConfig {
  final QrContentType type;
  final String data;
  final Color foregroundColor;
  final Color backgroundColor;
  final int size;
  final int errorCorrectionLevel; // 1=L, 2=M, 3=Q, 4=H
  final bool showLogo;

  const QrConfig({
    required this.type,
    required this.data,
    this.foregroundColor = const Color(0xFF0F172A),
    this.backgroundColor = Colors.white,
    this.size = 320,
    this.errorCorrectionLevel = 2,
    this.showLogo = false,
  });

  QrConfig copyWith({
    QrContentType? type,
    String? data,
    Color? foregroundColor,
    Color? backgroundColor,
    int? size,
    int? errorCorrectionLevel,
    bool? showLogo,
  }) {
    return QrConfig(
      type: type ?? this.type,
      data: data ?? this.data,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      size: size ?? this.size,
      errorCorrectionLevel: errorCorrectionLevel ?? this.errorCorrectionLevel,
      showLogo: showLogo ?? this.showLogo,
    );
  }

  /// Construit le payload final encodé dans le QR code.
  /// Pour le Wi-Fi, suit le format standard: WIFI:T:WPA;S:ssid;P:password;H:;;
  String encode() {
    switch (type) {
      case QrContentType.url:
        final trimmed = data.trim();
        if (trimmed.isEmpty) return '';
        if (!trimmed.startsWith('http://') &&
            !trimmed.startsWith('https://')) {
          return 'https://$trimmed';
        }
        return trimmed;
      case QrContentType.text:
        return data;
      case QrContentType.wifi:
        // data est attendu comme "SSID|PASSWORD|T:WPA|H:true"
        final parts = data.split('|');
        final ssid = parts.isNotEmpty ? parts[0] : '';
        final password = parts.length > 1 ? parts[1] : '';
        final auth = parts.length > 2 && parts[2].isNotEmpty
            ? parts[2].replaceFirst('T:', '')
            : 'WPA';
        final hidden = parts.length > 3 && parts[3].contains('true');
        final escapedSsid = ssid.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
        final escapedPwd =
            password.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
        return 'WIFI:T:$auth;S:"$escapedSsid";P:"$escapedPwd";${hidden ? 'H:true;' : ''};';
      case QrContentType.email:
        return 'mailto:${data.trim()}';
      case QrContentType.phone:
        return 'tel:${data.trim()}';
      case QrContentType.sms:
        return 'sms:${data.trim()}';
    }
  }
}

/// Presets de couleurs pour le générateur de QR.
class QrColorPreset {
  final String name;
  final Color foreground;
  final Color background;

  const QrColorPreset({
    required this.name,
    required this.foreground,
    required this.background,
  });

  static const List<QrColorPreset> defaults = [
    QrColorPreset(
      name: 'Classique',
      foreground: Color(0xFF0F172A),
      background: Colors.white,
    ),
    QrColorPreset(
      name: 'Océan',
      foreground: Color(0xFF0EA5E9),
      background: Color(0xFFF0F9FF),
    ),
    QrColorPreset(
      name: 'Forêt',
      foreground: Color(0xFF15803D),
      background: Color(0xFFF0FDF4),
    ),
    QrColorPreset(
      name: 'Coucher de soleil',
      foreground: Color(0xFFEA580C),
      background: Color(0xFFFFF7ED),
    ),
    QrColorPreset(
      name: 'Prune',
      foreground: Color(0xFF7C3AED),
      background: Color(0xFFF5F3FF),
    ),
    QrColorPreset(
      name: 'Nuit',
      foreground: Colors.white,
      background: Color(0xFF0F172A),
    ),
    QrColorPreset(
      name: 'Rubis',
      foreground: Color(0xFFE11D48),
      background: Color(0xFFFFF1F2),
    ),
    QrColorPreset(
      name: 'Ardoise',
      foreground: Color(0xFF334155),
      background: Color(0xFFF8FAFC),
    ),
  ];
}
