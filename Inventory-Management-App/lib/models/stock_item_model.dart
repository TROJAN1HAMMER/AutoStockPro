import 'package:app_inventory/models/product_models.dart';
import 'package:flutter/material.dart';

class InventoryItem {
  final String id;
  final Product? product;
  final String? scannedBy;
  final DateTime? expiryAt;
  final String? condition;
  final DateTime? lastScannedAt;
  final double? cost;
  final String? availablePercent;
  final String? stage;
  final String? location;

  InventoryItem({
    required this.id,
    this.product,
    this.scannedBy,
    this.expiryAt,
    this.condition,
    this.lastScannedAt,
    this.cost,
    this.availablePercent,
    this.stage,
    this.location
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] ?? '',
      product: json['raw_material'] != null ? Product.fromJson(json['raw_material']) : null,
      scannedBy: json['scanned_by'] as String?,
      expiryAt: json['expiry_at'] != null ? DateTime.parse(json['expiry_at']) : null,
      condition: json['condition'] as String?,
      lastScannedAt: json['last_scanned_at'] != null
          ? DateTime.parse(json['last_scanned_at'])
          : null,
      cost: json['cost'] != null ? json['cost'].toDouble() : 0.0,
      availablePercent: json['available_percent'] as String? ?? "0.0",
      stage: json['stage'] as String?,
      location: json['location'] as String? ?? ''
    );
  }

  Color get conditionColor {
    switch (condition?.toLowerCase()) {
      case 'good':
        return Colors.green;
      case 'expired':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
