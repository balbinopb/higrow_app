import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:higrow/app/constants/app_colors.dart';
import 'package:higrow/app/data/models/height_record.dart';
import 'package:intl/intl.dart';

/// A row showing a measurement's photo, owner name, date and height.
class MeasurementTile extends StatelessWidget {
  const MeasurementTile({
    super.key,
    required this.measurement,
    required this.username,
  });

  final HeightRecord measurement;
  final String username;

  static const double _imageSize = 64;
  static final DateFormat _dateFormat = DateFormat.yMMMMd();

  @override
  Widget build(BuildContext context) {
    final createdAt = measurement.createdAt;
    final heightCm = measurement.heightCm;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: Colors.orange.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildPhoto(context),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  createdAt != null ? _dateFormat.format(createdAt) : '-',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            heightCm != null ? '${heightCm.toStringAsFixed(2)} cm' : '-',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    final bytes = measurement.photoBytes;
    if (bytes == null) return _placeholder();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.memory(
        bytes,
        width: _imageSize,
        height: _imageSize,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        // Decode at display size instead of full resolution to save memory.
        cacheWidth:
            (_imageSize * MediaQuery.devicePixelRatioOf(context)).round(),
        errorBuilder: (_, __, ___) => _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: _imageSize,
      height: _imageSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.grey.withValues(alpha: 0.2),
      ),
      child: const Icon(Icons.image_not_supported, color: AppColors.grey),
    );
  }
}
