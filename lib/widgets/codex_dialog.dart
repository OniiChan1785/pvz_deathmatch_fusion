import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../models/zombie.dart';

class CodexDialog extends StatelessWidget {
  const CodexDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1B100D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 56, vertical: 38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFFFB347), width: 3),
      ),
      child: DefaultTabController(
        length: 3,
        child: SizedBox(
          width: 900,
          height: 640,
          child: Column(
            children: [
              _CodexHeader(onClose: () => Navigator.pop(context)),
              const TabBar(
                indicatorColor: Color(0xFFFFD84D),
                labelColor: Color(0xFFFFD84D),
                unselectedLabelColor: Color(0xFFFFDBCF),
                tabs: [
                  Tab(text: 'CÂY'),
                  Tab(text: 'DUNG HỢP'),
                  Tab(text: 'ZOMBIE'),
                ],
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    _PlantCodexTab(),
                    _FusionCodexTab(),
                    _ZombieCodexTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodexHeader extends StatelessWidget {
  final VoidCallback onClose;

  const _CodexHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: Color(0xFF3A2018),
        borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book, color: Color(0xFFFFD84D)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'SỔ TAY PVZ FUSION',
              style: TextStyle(
                color: Color(0xFFFFD84D),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Color(0xFFFFDBCF)),
          ),
        ],
      ),
    );
  }
}

class _PlantCodexTab extends StatelessWidget {
  const _PlantCodexTab();

  @override
  Widget build(BuildContext context) {
    final plants = [...shopPlants, ...fusionPlants];
    return _CodexScroll(
      children: [
        const _SectionTitle('7 hệ nguyên tố'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: PlantElement.values
              .map((element) => _ElementChip(element: element))
              .toList(),
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Loài cây'),
        ...plants.map((plant) => _PlantCard(plant: plant)),
      ],
    );
  }
}

class _FusionCodexTab extends StatelessWidget {
  const _FusionCodexTab();

  @override
  Widget build(BuildContext context) {
    return _CodexScroll(
      children: [
        const _SectionTitle('Công thức dung hợp'),
        ...fusionRecipes.map(
          (recipe) => _CodexCard(
            leading: '${recipe.first.icon} + ${recipe.second.icon}',
            title: '${recipe.first.name} + ${recipe.second.name}',
            subtitle:
                '= ${recipe.result.icon} ${recipe.result.name}\n${recipe.description}',
          ),
        ),
      ],
    );
  }
}

class _ZombieCodexTab extends StatelessWidget {
  const _ZombieCodexTab();

  @override
  Widget build(BuildContext context) {
    return _CodexScroll(
      children: [
        const _SectionTitle('Quân đoàn zombie'),
        ...zombieDefinitions.map(
          (zombie) => _CodexCard(
            leading: zombie.icon,
            title: zombie.name,
            subtitle:
                'HP ${zombie.hp}'
                '${zombie.armor > 0 ? ' / Giáp ${zombie.armor}' : ''}'
                ' / Tốc ${zombie.baseSpeed.toStringAsFixed(3)}\n'
                '${zombie.description}',
          ),
        ),
      ],
    );
  }
}

class _PlantCard extends StatelessWidget {
  final Plant plant;

  const _PlantCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    final recipes = fusionRecipes
        .where(
          (recipe) =>
              recipe.first.name == plant.name ||
              recipe.second.name == plant.name,
        )
        .toList();
    final fusionText = recipes.isEmpty
        ? 'Chưa có công thức dung hợp trực tiếp.'
        : recipes
              .map((recipe) {
                final partner = recipe.first.name == plant.name
                    ? recipe.second
                    : recipe.first;
                return '${partner.icon} ${partner.name} → ${recipe.result.icon} ${recipe.result.name}';
              })
              .join('\n');

    return _CodexCard(
      leading: plant.icon,
      title: plant.name,
      subtitle:
          'HP ${plant.maxHp} / ATK ${plant.attack} / Sun ${plant.cost}'
          ' / CD ${(plant.cooldownTicks / 20).toStringAsFixed(1)}s\n'
          'Hệ: ${_elementText(plant.elements)}\n'
          '$fusionText',
    );
  }
}

class _CodexScroll extends StatelessWidget {
  final List<Widget> children;

  const _CodexScroll({required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFD84D),
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CodexCard extends StatelessWidget {
  final String leading;
  final String title;
  final String subtitle;

  const _CodexCard({
    required this.leading,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2B1813),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF6D493F)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 58,
            child: Text(
              leading,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFFFDBCF),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ElementChip extends StatelessWidget {
  final PlantElement element;

  const _ElementChip({required this.element});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _elementColor(element).withAlpha(55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _elementColor(element)),
      ),
      child: Text(
        '${_elementIcon(element)} ${_elementName(element)}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

String _elementText(List<PlantElement> elements) {
  if (elements.isEmpty) return 'Không hệ';
  return elements
      .map((element) => '${_elementIcon(element)} ${_elementName(element)}')
      .join(', ');
}

String _elementIcon(PlantElement element) {
  switch (element) {
    case PlantElement.fire:
      return '🔥';
    case PlantElement.ice:
      return '❄️';
    case PlantElement.poison:
      return '☣️';
    case PlantElement.electric:
      return '⚡';
    case PlantElement.wind:
      return '🌪️';
    case PlantElement.light:
      return '☀️';
    case PlantElement.dark:
      return '🌑';
  }
}

String _elementName(PlantElement element) {
  switch (element) {
    case PlantElement.fire:
      return 'Lửa';
    case PlantElement.ice:
      return 'Băng';
    case PlantElement.poison:
      return 'Độc';
    case PlantElement.electric:
      return 'Điện';
    case PlantElement.wind:
      return 'Gió';
    case PlantElement.light:
      return 'Ánh Sáng';
    case PlantElement.dark:
      return 'Bóng Tối';
  }
}

Color _elementColor(PlantElement element) {
  switch (element) {
    case PlantElement.fire:
      return Colors.deepOrangeAccent;
    case PlantElement.ice:
      return Colors.cyanAccent;
    case PlantElement.poison:
      return Colors.lightGreenAccent;
    case PlantElement.electric:
      return Colors.yellowAccent;
    case PlantElement.wind:
      return Colors.tealAccent;
    case PlantElement.light:
      return Colors.amberAccent;
    case PlantElement.dark:
      return Colors.purpleAccent;
  }
}
