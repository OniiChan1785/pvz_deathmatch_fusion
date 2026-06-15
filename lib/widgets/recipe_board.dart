import 'package:flutter/material.dart';

class RecipeBoard extends StatelessWidget {
  final double width;

  const RecipeBoard({super.key, this.width = 360});

  static const _recipes = [
    ('🌱 + 🌱', '🌿', 'Double Pea'),
    ('🌻 + 🌻', '🌼', 'Twin Sunflower'),
    ('🌻 + 🌱', '🌞', 'Solar Shooter'),
    ('🌱 + ❄️', '🥶', 'Frozen Pea'),
    ('🌱 + 🪵', '☄️', 'Fire Pea'),
    ('🥔 + 🪵', '🌋', 'Magma Nut'),
    ('🌱 + 🎋', '🌩️', 'Electric Pea'),
    ('🥔 + 🎋', '🔋', 'Plasma Nut'),
    ('🌱 + 🍄', '🤢', 'Toxic Pea'),
    ('🥔 + 🍄', '🧫', 'Toxic Nut'),
    ('🌱 + 🌪️', '🍃', 'Gale Pea'),
    ('🌱 + 🌑', '🖤', 'Shadow Pea'),
    ('🌻 + ☀️', '🌟', 'Radiant Bloom'),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: const Color(0xFF2A1711),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFB347), width: 3),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF5B3025),
                borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book, color: Color(0xFFFFD84D)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'SỔ CÔNG THỨC FUSION',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFFFD84D),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                    tooltip: 'Đóng',
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.all(14),
                itemCount: _recipes.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final recipe = _recipes[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF140B08).withAlpha(190),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 92,
                          child: Text(
                            recipe.$1,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward,
                          color: Color(0xFFFFD84D),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(recipe.$2, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            recipe.$3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
