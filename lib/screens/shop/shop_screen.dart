import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/shop_item_card.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final user = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('商城')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.orange.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on,
                      color: Colors.orange, size: 32),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('可用积分',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall),
                      Text(
                        '${user.stats.pointsBalance}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('商品列表',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...shop.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ShopItemCard(
                  item: item,
                  userLevel: user.stats.currentLevel,
                  userPoints: user.stats.pointsBalance,
                  onRedeem: () => _redeem(
                      context,
                      item.id!,
                      item.pointCost,
                      item.requiredLevel,
                      item.name),
                ),
              )),
          if (shop.redemptions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('兑换记录',
                style:
                    Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...shop.redemptions.map((r) => ListTile(
                  dense: true,
                  title: Text('兑换了商品 #${r.shopItemId}'),
                  subtitle: Text(
                      '-${r.pointsSpent} 积分 · ${r.redeemedAt.substring(0, 10)}'),
                  leading: const Icon(Icons.receipt_long,
                      color: Colors.grey),
                )),
          ],
        ],
      ),
    );
  }

  void _redeem(BuildContext context, int itemId, int cost,
      int reqLevel, String itemName) async {
    final shop = context.read<ShopProvider>();
    final user = context.read<UserProvider>();
    final error = await shop.redeem(itemId, cost, reqLevel,
        user.stats.currentLevel, user.stats.pointsBalance);
    if (error != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error)));
      }
      return;
    }
    await user.spendPoints(cost);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$itemName 兑换成功！')));
    }
  }
}
