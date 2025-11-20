import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:ice/domain/model/credit.dart';
import 'package:ice/domain/model/inventory.dart';
import 'package:ice/domain/model/statistic.dart';
import 'package:ice/domain/model/trip_summary.dart';
import 'package:ice/domain/service/dashboard.dart';
import 'package:ice/entity/post_dashboard_entity.dart';

class DashboardImpl extends IDashboard {
  @override
  Future<List<Statistic>> getListOfStatistic() async {
    PostDashboardEntity entity = PostDashboardEntity();
    PostDashboardResponse response = await entity.execute(PostDashboardRequest(date: DateTime.now()));

    return [
      Statistic(id: utils.strings.generateRandomId(), name: "Sales (RM)", value: Decimal.value(response.sales)),
      Statistic(id: utils.strings.generateRandomId(), name: "Payment Collected (RM)", value: Decimal.value(response.cash)),
      Statistic(id: utils.strings.generateRandomId(), name: "Product Sold", value: Decimal.value(2, decimal: 0)),
      Statistic(id: utils.strings.generateRandomId(), name: "Credit Note (RM)", value: Decimal.value(2, decimal: 0)),
    ];
  }

  @override
  Future<Credit> getTotalCreditNote() async {
    return Credit(isNegative: false, value: Decimal.value(324));
  }

  @override
  Future<TripSummary> getTripSummary() async {
    PostDashboardEntity entity = PostDashboardEntity();
    PostDashboardResponse response = await entity.execute(PostDashboardRequest(date: DateTime.now()));
    debugPrint("response trip: 22");

    return TripSummary(
      sales: Decimal.value(response.sales),
      cash: Decimal.value(response.cash),
      credit: Decimal.value(response.credit),
      inventorySold: response.productsold?.details?.map((e) {
            return Inventory(
              id: "",
              name: e.name ?? "",
              price: Decimal.value(e.price),
              unit: Decimal.value(e.quantity, decimal: 0),
              type: InventoryType.ice,
            );
          }).toList() ??
          [],
      tripInfo: response.trip
              ?.map((e) => TripInfo(
                    driver: e.driverName ?? "",
                    lorryNo: e.lorryno ?? "",
                    kelindan: e.kelindanName ?? "",
                  ))
              .toList() ??
          [],
      ewallet: Decimal.value(response.tng),
      cashLeft: Decimal.value(response.cashLeft),
      cheque: Decimal.value(response.cheque),
      bankIn: Decimal.value(response.onlinebank),
      inventoryBalance: response.stock
        ?.map((inv) => Wastage(
              name:     inv.name,
              quantity: inv.quantity
            ))
        .toList() 
        ?? [],
       wastageList: response.wastage?.map((e) {
            return Inventory(
              id: "",
              name: e.name ?? "",
              price: Decimal.value(0),
              unit: Decimal.value(e.quantity, decimal: 0),
              type: InventoryType.ice,
            );
          }).toList() ??
          [],
    );
  }
}
