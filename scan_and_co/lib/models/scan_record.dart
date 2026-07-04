import 'dart:convert';

/// Représente un type d'enregistrement scanné dans l'historique.
enum ScanType { barcode, qr }

extension ScanTypeX on ScanType {
  String get label {
    switch (this) {
      case ScanType.barcode:
        return 'Code-barres';
      case ScanType.qr:
        return 'QR Code';
    }
  }

  String get name => toString().split('.').last;

  static ScanType fromName(String? name) {
    switch (name) {
      case 'qr':
        return ScanType.qr;
      case 'barcode':
      default:
        return ScanType.barcode;
    }
  }
}

/// Modèle représentant un scan sauvegardé dans l'historique local.
class ScanRecord {
  final String id;
  final String code;
  final ScanType type;
  final DateTime scannedAt;
  final String? productName;
  final String? brand;
  final String? imageUrl;
  final String? nutriscore;
  final Map<String, dynamic> extras;

  const ScanRecord({
    required this.id,
    required this.code,
    required this.type,
    required this.scannedAt,
    this.productName,
    this.brand,
    this.imageUrl,
    this.nutriscore,
    this.extras = const {},
  });

  factory ScanRecord.fromBarcode(String code, {Map<String, dynamic>? product}) {
    return ScanRecord(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      code: code,
      type: ScanType.barcode,
      scannedAt: DateTime.now(),
      productName: product?['product_name'] as String?,
      brand: product?['brands'] as String?,
      imageUrl: product?['image_front_small_url'] as String?,
      nutriscore: (product?['nutriscore_grade'] as String?)?.toLowerCase(),
      extras: product ?? {},
    );
  }

  factory ScanRecord.fromQr(String code) {
    return ScanRecord(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      code: code,
      type: ScanType.qr,
      scannedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'type': type.name,
        'scannedAt': scannedAt.toIso8601String(),
        'productName': productName,
        'brand': brand,
        'imageUrl': imageUrl,
        'nutriscore': nutriscore,
        'extras': extras,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String,
      code: json['code'] as String,
      type: ScanTypeX.fromName(json['type'] as String?),
      scannedAt: DateTime.parse(json['scannedAt'] as String),
      productName: json['productName'] as String?,
      brand: json['brand'] as String?,
      imageUrl: json['imageUrl'] as String?,
      nutriscore: json['nutriscore'] as String?,
      extras: Map<String, dynamic>.from(json['extras'] as Map? ?? {}),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory ScanRecord.fromJsonString(String raw) =>
      ScanRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  ScanRecord copyWith({Map<String, dynamic>? extras}) {
    return ScanRecord(
      id: id,
      code: code,
      type: type,
      scannedAt: scannedAt,
      productName: productName,
      brand: brand,
      imageUrl: imageUrl,
      nutriscore: nutriscore,
      extras: extras ?? this.extras,
    );
  }
}
