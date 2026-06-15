import 'package:flutter/material.dart';
import '../models/plant.dart';

class ShopSidebar extends StatelessWidget {
  final int sun;
  final Plant? selectedPlant;
  final List<Plant> plants;
  final Map<String, int> cooldowns;
  final Function(Plant) onPlantSelected;

  const ShopSidebar({
    super.key,
    required this.sun,
    required this.selectedPlant,
    required this.plants,
    required this.cooldowns,
    required this.onPlantSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      color: Colors.brown[300],
      child: Column(
        children: [
          const SizedBox(height: 10),
          const Text(
            'CỬA HÀNG',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Divider(thickness: 2, color: Colors.brown),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: plants.length,
              itemBuilder: (context, index) {
                final plant = plants[index];
                final cooldown = cooldowns[plant.id] ?? 0;
                final cooldownProgress = plant.cooldownTicks == 0
                    ? 0.0
                    : cooldown / plant.cooldownTicks;
                final isSelected = selectedPlant == plant;
                final canAfford = sun >= plant.cost;
                final isReady = cooldown <= 0;
                final canUse = canAfford && isReady;

                return GestureDetector(
                  onTap: () {
                    if (canUse) onPlantSelected(plant);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: canUse ? Colors.white : Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? Colors.greenAccent[700]!
                            : Colors.brown[700]!,
                        width: isSelected ? 3 : 1,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: Colors.greenAccent.withAlpha(150),
                            blurRadius: 10,
                          ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Opacity(
                          opacity: canUse ? 1 : 0.55,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                plant.name,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                plant.icon,
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: canAfford
                                      ? Colors.orangeAccent
                                      : Colors.grey,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${plant.cost} ☀️',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isReady)
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(105),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${(cooldown / 20).ceil()}s',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black,
                                        offset: Offset(1, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (!isReady)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: LinearProgressIndicator(
                              minHeight: 5,
                              value: 1 - cooldownProgress.clamp(0.0, 1.0),
                              backgroundColor: Colors.black26,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.lightGreenAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
