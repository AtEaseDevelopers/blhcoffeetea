
import 'package:flutter_one/model/decimal.dart';
import 'package:ice/domain/model/credit.dart';
import 'package:ice/domain/model/inventory.dart';

class DeliveryOrder {
  final String id;
  final String doNo;
  final Credit updatedCredit;
  final Decimal paidAmount;
  final Decimal totalAmount;
  final String to;
  final DateTime? issueOn;
  final List<Inventory> inventories;

  DeliveryOrder({
    required this.id,
    required this.doNo,
    required this.updatedCredit,
    required this.paidAmount,
    required this.totalAmount,
    required this.to,
    required this.issueOn,
    required this.inventories,
  });
}
