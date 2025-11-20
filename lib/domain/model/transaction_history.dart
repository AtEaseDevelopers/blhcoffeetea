import 'package:flutter_one/model/decimal.dart';
import 'package:ice/domain/model/credit.dart';

abstract class TransactionHistory {
  final List<InventoryTransaction> transaction;

  String get title;

  TransactionHistory({required this.transaction});
}

class OpeningTransaction extends TransactionHistory {
  OpeningTransaction({required super.transaction});

  @override
  String get title => "Opening";
}

class StockInTransaction extends TransactionHistory {
  StockInTransaction({required super.transaction});

  @override
  String get title => "Stock In";
}

class StockOutTransaction extends TransactionHistory {
  StockOutTransaction({required super.transaction});

  @override
  String get title => "Stock Out";
}

class InvoiceTransaction extends TransactionHistory {
  InvoiceTransaction({required super.transaction});

  @override
  String get title => "Invocie";
}

class TransferTransaction extends TransactionHistory {
  TransferTransaction({required super.transaction});

  @override
  String get title => "Transfer";
}

class InventoryTransaction {
  final String id;
  final String name;
  final Credit quantity;

  InventoryTransaction({required this.id, required this.name, required this.quantity});
}
