import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ScrapItem {
  final String id;
  final String name;
  final String category;
  final double pricePerKg;
  final String trend;
  final IconData icon;
  final String description;

  const ScrapItem({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerKg,
    required this.trend,
    required this.icon,
    required this.description,
  });

  static const List<ScrapItem> defaultCatalog = [
    ScrapItem(
      id: 'newspaper',
      name: 'Newspaper',
      category: 'Paper',
      pricePerKg: 17.0,
      trend: 'Stable',
      icon: LucideIcons.bookOpen,
      description:
          'Includes old newspapers, magazines, and notebooks. Please ensure they are dry and not contaminated with food waste.',
    ),
    ScrapItem(
      id: 'books',
      name: 'Books',
      category: 'Paper',
      pricePerKg: 16.0,
      trend: 'Stable',
      icon: LucideIcons.library,
      description:
          'Old textbooks, novels, and hardbounds. Heavily damaged or missing covers are also accepted.',
    ),
    ScrapItem(
      id: 'office_paper',
      name: 'Office Paper',
      category: 'Paper',
      pricePerKg: 14.0,
      trend: 'Up',
      icon: LucideIcons.fileText,
      description:
          'Office documents, printing paper, and white paper files kept dry and sorted.',
    ),
    ScrapItem(
      id: 'cardboard',
      name: 'Cardboard',
      category: 'Cardboard',
      pricePerKg: 10.0,
      trend: 'Up',
      icon: LucideIcons.package,
      description:
          'Shipping boxes, packaging, and brown paper. Please flatten the boxes to save space.',
    ),
  ];
}
