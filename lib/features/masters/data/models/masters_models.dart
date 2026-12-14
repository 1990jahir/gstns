import 'package:flutter/material.dart';

/// Model representing an Item matching the GSTSOF web table columns:
/// SL. No, Action, Item Name, SKU/Code, HSN/SAC, Category, Unit, Sale Price, Purchase Price, Tax Rate, Stock Status
class ItemModel {
  final int slNo;
  final String name;
  final String sku;
  final String hsn;
  final String category;
  final String unit;
  final String salePrice;
  final String purchasePrice;
  final String taxRate;
  final String stock;
  final String status;
  final Color statusColor;

  const ItemModel({
    required this.slNo,
    required this.name,
    required this.sku,
    required this.hsn,
    required this.category,
    required this.unit,
    required this.salePrice,
    required this.purchasePrice,
    required this.taxRate,
    required this.stock,
    required this.status,
    required this.statusColor,
  });
}

class CategoryModel {
  final int slNo;
  final String name;
  final String itemCount;
  final IconData icon;
  final Color color;
  final List<String> subCategories;

  const CategoryModel({
    required this.slNo,
    required this.name,
    required this.itemCount,
    required this.icon,
    required this.color,
    required this.subCategories,
  });
}

class TransporterModel {
  final int slNo;
  final String name;
  final String transporterId;
  final String contactPerson;
  final String phone;
  final String activeVehicles;
  final String status;

  const TransporterModel({
    required this.slNo,
    required this.name,
    required this.transporterId,
    required this.contactPerson,
    required this.phone,
    required this.activeVehicles,
    required this.status,
  });
}
