import 'package:flutter/material.dart';
import '../models/shop_item.dart';

class ShopItemCard extends StatelessWidget {
  final ShopItem item;
  final int userLevel;
  final int userPoints;
  final VoidCallback onRedeem;
  final VoidCallback? onLongPress;

  const ShopItemCard({
    super.key,
    required this.item,
    required this.userLevel,
    required this.userPoints,
    required this.onRedeem,
    this.onLongPress,
  });

  bool get _canAfford => userPoints >= item.pointCost;
  bool get _levelMet => userLevel >= item.requiredLevel;
  bool get _canRedeem => _canAfford && _levelMet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GestureDetector(
      onLongPress: onLongPress,
      child: Card(
        child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: theme.textTheme.titleSmall),
            if (item.description != null) ...[
              const SizedBox(height: 4),
              Text(item.description!, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item.pointCost} 积分',
                        style: TextStyle(
                          color: _canAfford ? scheme.primary : scheme.error,
                          fontWeight: FontWeight.bold,
                        )),
                    Text('需要 Lv.${item.requiredLevel}',
                        style: TextStyle(
                          fontSize: 12,
                          color: _levelMet ? scheme.primary : scheme.error,
                        )),
                  ],
                ),
                FilledButton(
                  onPressed: _canRedeem ? onRedeem : null,
                  child: const Text('兑换'),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
