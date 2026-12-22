import 'dart:convert';
import 'dart:typed_data';

/// A single height measurement returned by the backend.
class HeightRecord {
  HeightRecord({
    required this.id,
    this.photoBase64,
    this.heightCm,
    this.createdAt,
  });

  factory HeightRecord.fromJson(Map<String, dynamic> json) {
    final photo = json['photo_base64'];
    final createdAt = json['created_at'];

    return HeightRecord(
      id: json['id'].toString(),
      photoBase64: photo is String && photo.isNotEmpty ? photo : null,
      heightCm: _parseDouble(json['predicted_height_cm']),
      createdAt:
          createdAt == null
              ? null
              : DateTime.tryParse(createdAt.toString())?.toLocal(),
    );
  }

  final String id;
  final String? photoBase64;
  final double? heightCm;

  /// Creation time in the device's local time zone, or `null` if missing or
  /// unparseable.
  final DateTime? createdAt;

  /// Decoded photo bytes, computed once and cached so list rebuilds do not
  /// re-decode the image. `null` when there is no photo or it is invalid.
  late final Uint8List? photoBytes = _decodePhoto(photoBase64);

  /// Whether the record has both a height and a displayable photo.
  bool get isComplete => heightCm != null && photoBytes != null;

  static double? _parseDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static Uint8List? _decodePhoto(String? data) {
    if (data == null) return null;
    // Tolerate data URIs such as "data:image/jpeg;base64,...".
    final commaIndex = data.indexOf(',');
    final payload =
        data.startsWith('data:') && commaIndex != -1
            ? data.substring(commaIndex + 1)
            : data;
    try {
      return base64Decode(payload);
    } on FormatException {
      return null;
    }
  }
}
