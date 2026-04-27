import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/database/database_helper.dart';
import '../models/shop_item.dart';
import '../models/redemption.dart';

class ShopProvider extends ChangeNotifier {
  List<ShopItem> _items = [];
  List<Redemption> _redemptions = [];
  bool _isLoading = false;

  List<ShopItem> get items => _items.where((i) => i.isActive).toList();
  List<Redemption> get redemptions => _redemptions;
  bool get isLoading => _isLoading;

  Future<void> loadShopItems() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final itemMaps = await db.query('shop_items');
    _items = itemMaps.map((m) => ShopItem.fromMap(m)).toList();
    final redeemMaps =
        await db.query('redemptions', orderBy: 'redeemed_at DESC');
    _redemptions = redeemMaps.map((m) => Redemption.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addShopItem(ShopItem item) async {
    final db = await DatabaseHelper.instance.database;
    final id = await db.insert('shop_items', item.toMap());
    _items.add(item.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateShopItem(ShopItem item) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('shop_items', item.toMap(),
        where: 'id = ?', whereArgs: [item.id]);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index >= 0) {
      _items[index] = item;
      notifyListeners();
    }
  }

  Future<void> deleteShopItem(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('shop_items', {'is_active': 0},
        where: 'id = ?', whereArgs: [id]);
    final index = _items.indexWhere((i) => i.id == id);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(isActive: false);
      notifyListeners();
    }
  }

  Future<String?> redeem(int shopItemId, int pointCost, int requiredLevel,
      int userLevel, int userPoints) async {
    if (userLevel < requiredLevel) return '等级不足，需要 Lv$requiredLevel';
    if (userPoints < pointCost) return '积分不足';

    final db = await DatabaseHelper.instance.database;
    final now = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    final redemption = Redemption(
      shopItemId: shopItemId,
      pointsSpent: pointCost,
      redeemedAt: now,
    );
    await db.insert('redemptions', redemption.toMap());
    _redemptions.insert(
        0,
        Redemption(
          shopItemId: shopItemId,
          pointsSpent: pointCost,
          redeemedAt: now,
        ));
    notifyListeners();
    return null;
  }
}
