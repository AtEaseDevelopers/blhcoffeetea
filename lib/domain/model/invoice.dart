import 'package:flutter_one/model/decimal.dart';
import 'package:ice/domain/model/credit.dart';
import 'package:ice/domain/model/inventory.dart';

class Invoice {
  final String id;
  final String invoiceNo;
  final String to;
  final DateTime? issueOn;
  final List<Inventory> inventories;

  Invoice({
    required this.id,
    required this.invoiceNo,
    required this.to,
    required this.issueOn,
    required this.inventories,
  });
}
