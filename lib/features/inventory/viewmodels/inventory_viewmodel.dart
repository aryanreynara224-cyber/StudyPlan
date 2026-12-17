import 'package:flutter/foundation.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/inventory_item.dart';
import '../../../data/models/reward_drop.dart';
import '../../../data/repositories/user_data_repository.dart';

class InventoryViewModel extends ChangeNotifier {
  InventoryViewModel({required UserDataRepository dataRepo})
      : _dataRepo = dataRepo;

  final UserDataRepository _dataRepo;

  String? _uid;
  List<InventoryItem> _items = [];
  List<RewardDrop> _rewards = [];
  bool _isLoading = false;

  List<InventoryItem> get items => _items;
  List<RewardDrop> get rewards => _rewards;
  bool get isLoading => _isLoading;

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _dataRepo.getInventory(uid),
      _dataRepo.getRewards(uid),
    ]);
    _items = results[0] as List<InventoryItem>;
    _rewards = results[1] as List<RewardDrop>;

    _isLoading = false;
    notifyListeners();
  }

  void clearSession() {
    _uid = null;
    _items = [];
    _rewards = [];
    notifyListeners();
  }

  int quantityOf(String itemId) {
    for (final item in _items) {
      if (item.itemId == itemId) return item.quantity;
    }
    return 0;
  }

  List<InventoryItem> itemsOfType(InventoryItemType type) {
    return _items.where((inv) {
      final def = PlantCatalog.findItem(inv.itemId);
      return def != null && def.type == type && inv.quantity > 0;
    }).toList();
  }

  Future<void> addItem(String itemId, {int amount = 1}) async {
    final uid = _uid;
    if (uid == null || amount <= 0) return;

    final existingIdx = _items.indexWhere((e) => e.itemId == itemId);
    final now = DateTime.now();
    late InventoryItem updated;
    if (existingIdx >= 0) {
      final current = _items[existingIdx];
      updated = current.copyWith(
        quantity: current.quantity + amount,
        updatedAt: now,
      );
      _items[existingIdx] = updated;
    } else {
      updated = InventoryItem(
        id: '${uid}_$itemId',
        uid: uid,
        itemId: itemId,
        quantity: amount,
        updatedAt: now,
      );
      _items = [..._items, updated];
    }

    await _dataRepo.saveInventoryItem(updated);
    notifyListeners();
  }

  /// Atomically consumes [amount] of [itemId]. Returns false if stock is insufficient.
  Future<bool> consumeItem(String itemId, {int amount = 1}) async {
    final uid = _uid;
    if (uid == null || amount <= 0) return false;

    final idx = _items.indexWhere((e) => e.itemId == itemId);
    if (idx < 0 || _items[idx].quantity < amount) {
      return false;
    }

    final current = _items[idx];
    final nextQty = current.quantity - amount;
    final updated = current.copyWith(
      quantity: nextQty,
      updatedAt: DateTime.now(),
    );
    await _dataRepo.saveInventoryItem(updated);
    if (nextQty <= 0) {
      _items.removeAt(idx);
    } else {
      _items[idx] = updated;
    }
    notifyListeners();
    return true;
  }

  Future<void> recordRewardDrop(RewardDrop reward, {int quantity = 1}) async {
    await _dataRepo.saveReward(reward);
    _rewards = [reward, ..._rewards];
    await addItem(reward.itemId, amount: quantity);
  }
}
