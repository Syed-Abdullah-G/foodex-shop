import 'package:flutter/material.dart';

class FoodCategoryChips extends StatefulWidget {
  const FoodCategoryChips({
    super.key, 
    required this.option, 
    required this.onCategorySelected
  });
  final String option;
  final Function(String) onCategorySelected;

  @override
  State<FoodCategoryChips> createState() => _FoodCategoryChipsState();
}

class _FoodCategoryChipsState extends State<FoodCategoryChips> {
  int? _selectedIndex;

  final List<Map<String, dynamic>> _categories = [
    {'icon': '🥗', 'label': 'Veg'},
    {'icon': '🥩', 'label': 'Non-Halal'},
    {
      'icon': Image.asset(
        "assets/chip_icons/halal symbol.png",
        height: 30,
        width: 30,
      ),
      'label': 'Halal'
    },
    {'icon': '🍰', 'label': 'Bakery'},
    {'icon': '🍨', 'label': 'Diary'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...List.generate(
            _categories.length,
            (index) => Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                    widget.onCategorySelected(_categories[index]['label']);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _selectedIndex == index 
                        ? Colors.redAccent 
                        : const Color(0xFFFEECD9),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    children: [
                      _categories[index]['icon'] is String
                          ? Text(
                              _categories[index]['icon'] as String,
                              style: const TextStyle(fontSize: 18),
                            )
                          : _categories[index]['icon'] as Widget,
                      const SizedBox(width: 8),
                      Text(
                        _categories[index]['label'] as String,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: _selectedIndex == index 
                              ? Colors.white 
                              : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}