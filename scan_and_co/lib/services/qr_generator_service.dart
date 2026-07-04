import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/qr_config.dart';

/// Service utilitaire pour générer et exporter des QR codes.
///
/// Utilise qr_flutter (port Dart de ZXing) pour la génération, et
/// `RepaintBoundary` + `toImage` pour exporter en PNG.
class QrGeneratorService {
  /// Construit le widget QR à afficher à l'écran.
  Widget buildQrWidget(QrConfig config) {
    final data = config.encode();
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: config.size.toDouble(),
      backgroundColor: config.backgroundColor,
      foregroundColor: config.foregroundColor,
      errorCorrectionLevel: config.errorCorrectionLevel,
      gapless: true,
      padding: const EdgeInsets.all(16),
      eyeStyle: QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: config.foregroundColor,
      ),
      dataModuleStyle: QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: config.foregroundColor,
      ),
    );
  }

  /// Exporte un widget QR (enveloppé dans un RepaintBoundary) en image PNG.
  ///
  /// [boundaryKey] doit être la GlobalKey associée au RepaintBoundary.
  Future<ui.Image?> renderToImage(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final boundary = boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;
    return boundary.toImage(pixelRatio: pixelRatio);
  }

  /// Construit et valide une chaîne Wi-Fi pour le formulaire.
  static String buildWifiPayload({
    required String ssid,
    required String password,
    required String auth,
    bool hidden = false,
  }) {
    final escapedSsid = ssid.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    final escapedPwd = password.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return 'WIFI:T:$auth;S:"$escapedSsid";P:"$escapedPwd";${hidden ? 'H:true;' : ''};';
  }
}
