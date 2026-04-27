import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/shop_item.dart';
import '../../providers/shop_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/achievement_provider.dart';
import '../../widgets/shop_item_card.dart';

const _celebrationQuotes = [
  '每一次奖励自己，都是对努力的最好肯定。',
  '人生不只眼前的苟且，还有你用积分换来的诗和远方。',
  '你不是在消遣时间，你是在用行动兑换想要的生活。',
  '小的奖励，是给自己继续前行的理由。',
  '每一个打卡，都在将你推向更好的自己。',
  '努力的意义，就是你值得这一切。',
  '不要等到完美才奖励自己，进步本身就值得庆祝。',
  '你今天的每一分努力，都会变成明天可以兑换的快乐。',
];

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final user = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('商城')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addShopItem,
        child: const Icon(Icons.add),
      ),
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
                  onLongPress: () => _editShopItem(item),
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

  void _addShopItem() {
    final nameCtl = TextEditingController();
    final descCtl = TextEditingController();
    final costCtl = TextEditingController();
    final levelCtl = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('添加商品'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtl,
                decoration:
                    const InputDecoration(labelText: '名称')),
            TextField(
                controller: descCtl,
                decoration:
                    const InputDecoration(labelText: '描述')),
            TextField(
                controller: costCtl,
                decoration:
                    const InputDecoration(labelText: '积分花费'),
                keyboardType: TextInputType.number),
            TextField(
                controller: levelCtl,
                decoration:
                    const InputDecoration(labelText: '所需等级'),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          FilledButton(
            onPressed: () {
              if (nameCtl.text.isNotEmpty) {
                context.read<ShopProvider>().addShopItem(ShopItem(
                      name: nameCtl.text,
                      description: descCtl.text.isNotEmpty
                          ? descCtl.text
                          : null,
                      pointCost:
                          int.tryParse(costCtl.text) ?? 100,
                      requiredLevel:
                          int.tryParse(levelCtl.text) ?? 1,
                    ));
              }
              Navigator.pop(ctx);
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  void _editShopItem(ShopItem item) {
    final nameCtl = TextEditingController(text: item.name);
    final descCtl =
        TextEditingController(text: item.description ?? '');
    final costCtl =
        TextEditingController(text: '${item.pointCost}');
    final levelCtl =
        TextEditingController(text: '${item.requiredLevel}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('编辑商品'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtl,
                decoration:
                    const InputDecoration(labelText: '名称')),
            TextField(
                controller: descCtl,
                decoration:
                    const InputDecoration(labelText: '描述')),
            TextField(
                controller: costCtl,
                decoration:
                    const InputDecoration(labelText: '积分花费'),
                keyboardType: TextInputType.number),
            TextField(
                controller: levelCtl,
                decoration:
                    const InputDecoration(labelText: '所需等级'),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          TextButton(
            onPressed: () {
              context
                  .read<ShopProvider>()
                  .deleteShopItem(item.id!);
              Navigator.pop(ctx);
            },
            child:
                const Text('删除', style: TextStyle(color: Colors.red)),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtl.text.isNotEmpty) {
                context
                    .read<ShopProvider>()
                    .updateShopItem(item.copyWith(
                          name: nameCtl.text,
                          description: descCtl.text.isNotEmpty
                              ? descCtl.text
                              : null,
                          pointCost: int.tryParse(costCtl.text) ??
                              item.pointCost,
                          requiredLevel:
                              int.tryParse(levelCtl.text) ??
                                  item.requiredLevel,
                        ));
              }
              Navigator.pop(ctx);
            },
            child: const Text('保存'),
          ),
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
    context.read<AchievementProvider>().checkAndAward(
          totalCheckins: 0,
          currentStreak: 0,
          totalXp: 0,
          currentLevel: 0,
          allDimsCheckedToday: false,
          hasRedemption: true,
        );
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration,
                  color: Colors.orange, size: 48),
              const SizedBox(height: 12),
              Text(
                '恭喜你成功兑换$itemName！',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                _celebrationQuotes[
                    DateTime.now().millisecondsSinceEpoch %
                        _celebrationQuotes.length],
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('太好了！'),
              ),
            ],
          ),
        ),
      );
    }
  }
}
