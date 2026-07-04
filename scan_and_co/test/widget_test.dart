import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:scan_and_co/models/qr_config.dart';
import 'package:scan_and_co/widgets/qr_color_picker.dart';

void main() {
  group('QrConfig.encode()', () {
    test('URL est préfixée de https:// si manquant', () {
      final config = QrConfig(type: QrContentType.url, data: 'exemple.com');
      expect(config.encode(), 'https://exemple.com');
    });

    test('URL avec http:// reste inchangée', () {
      final config =
          QrConfig(type: QrContentType.url, data: 'http://exemple.com');
      expect(config.encode(), 'http://exemple.com');
    });

    test('Texte est retourné tel quel', () {
      final config =
          QrConfig(type: QrContentType.text, data: 'Bonjour le monde');
      expect(config.encode(), 'Bonjour le monde');
    });

    test('Email génère mailto:', () {
      final config = QrConfig(
          type: QrContentType.email, data: 'contact@exemple.com');
      expect(config.encode(), 'mailto:contact@exemple.com');
    });

    test('Téléphone génère tel:', () {
      final config =
          QrConfig(type: QrContentType.phone, data: '+33612345678');
      expect(config.encode(), 'tel:+33612345678');
    });

    test('SMS génère sms:', () {
      final config = QrConfig(type: QrContentType.sms, data: '+33612345678');
      expect(config.encode(), 'sms:+33612345678');
    });

    test('Wi-Fi encode en format WIFI:T:WPA;S:...;P:...;;', () {
      final config = QrConfig(
        type: QrContentType.wifi,
        data: 'MonWifi|secret123|T:WPA|false',
      );
      final encoded = config.encode();
      expect(encoded, contains('WIFI:T:WPA;'));
      expect(encoded, contains('S:"MonWifi"'));
      expect(encoded, contains('P:"secret123"'));
    });

    test('Wi-Fi hidden inclut H:true', () {
      final config = QrConfig(
        type: QrContentType.wifi,
        data: 'MonWifi|secret123|T:WPA|true',
      );
      expect(config.encode(), contains('H:true'));
    });
  });

  testWidgets('QrColorPicker affiche tous les presets', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QrColorPicker(
            selected: QrColorPreset.defaults.first,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    for (final preset in QrColorPreset.defaults) {
      expect(find.text(preset.name), findsOneWidget);
    }
  });
}
