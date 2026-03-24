// lib/widgets/filter_button.dart
import 'package:flutter/material.dart';
import '../utils/colors.dart';

class FilterButtons extends StatelessWidget {

  final int selectedIndex;
  final Function(int) onChanged;

  const FilterButtons({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  // SWAPPED ORDER: THREADS first, then MUSIC
  final filters = const ["THREADS", "MUSIC"];

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [

          for(int i=0;i<filters.length;i++)
            Padding(
              padding: const EdgeInsets.only(right:8),
              child: GestureDetector(
                onTap: ()=>onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal:16,vertical:10),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? AppColors.spotifyGreen
                        : Colors.grey[900],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    filters[i],
                    style: TextStyle(
                      color: selectedIndex == i
                          ? Colors.black
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

          const Spacer(),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.spotifyGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search,color: Colors.black),
          )
        ],
      ),
    );
  }
}