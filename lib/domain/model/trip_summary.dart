import 'package:flutter_one/model/decimal.dart';
import 'package:ice/domain/model/inventory.dart';
import 'package:ice/entity/post_dashboard_entity.dart';

class TripSummary {
  final Decimal sales;
  final Decimal cash;
  final Decimal credit;
  final Decimal ewallet;
  final Decimal cashLeft;
  final Decimal cheque;
  final Decimal bankIn;
  final List<Inventory> inventorySold;
  final List<TripInfo> tripInfo;
  final List<Wastage> inventoryBalance;
  final List<Inventory> wastageList;
  
  int get totalProductSold {
    if (inventorySold.isEmpty) {
      return 0;
    }

    if (inventorySold.length == 1) {
      return inventorySold.first.unit.amount.toInt();
    }

    return inventorySold.map((e) => e.unit.amount.toInt()).toList().reduce((a, b) => a + b).toInt();
  }

  TripSummary({
    required this.sales,
    required this.cash,
    required this.credit,
    required this.ewallet,
    required this.cashLeft,
    required this.cheque,
    required this.bankIn,
    required this.inventorySold,
    required this.tripInfo,
    required this.inventoryBalance,
    required this.wastageList,
  });
}

class TripInfo {
  final String driver;
  final String lorryNo;
  final String kelindan;

  TripInfo({required this.driver, required this.lorryNo, required this.kelindan});
}
