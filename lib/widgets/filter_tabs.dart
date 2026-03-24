// lib/widgets/filter_tabs.dart
import 'package:flutter/material.dart';

class FilterTabs extends StatelessWidget {
  const FilterTabs({super.key});

  Widget chip(String label) {
    return ChoiceChip(
      label: Text(label),
      selected: true,
      selectedColor: Colors.green,
      labelStyle: const TextStyle(color: Colors.black),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // SWAPPED ORDER: THREADS first, then MUSIC
          chip("THREADS"),
          const SizedBox(width: 10),
          chip("MUSIC"),
          const Spacer(),
          const Icon(Icons.circle_outlined, color: Colors.green),
        ],
      ),
    );
  }
}