import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:ice/api_returned_executor.dart';
import 'package:ice/domain/model/inventory.dart';
import 'package:ice/extension/utility_extension.dart';

class PostDashboardEntity extends ApiDictReturnedExecutor<PostDashboardRequest, PostDashboardResponse> {
  @override
  PostDashboardResponse decodeResult(Map<String, dynamic> json) {
    return PostDashboardResponse.fromJson(json);
  }

  @override
  String get path => "api/v1/driver/dashboard";

  @override
  Future<Map<String, dynamic>> run(PostDashboardRequest request) async {
    Map<String, dynamic> response =await utils.https.postRequest(
      baseUrl: utils.environment.baseUrl,
      path: path,
      headers: await headers,
      data: {
        "date": utils.dateTime.format(format: "yyyy-MM-dd", dateTime: request.date),
      },
    );
    String json = jsonEncode(response);

    
    return response;
  }

  @override
  bool get isIgnoreStatus => true;
}

class PostDashboardRequest {
  final DateTime date;

  PostDashboardRequest({required this.date});
}

class PostDashboardResponse {
  num? sales;
  num? cash;
  num? cashLeft;
  num? bankIn;
  List<Wastage>? wastage;
  num? credit;
  num? onlinebank;
  num? tng;
  num? cheque;
  Productsold? productsold;
  Productfoc? productfoc;
  List<Trip>? trip;
  List<Wastage>? stock;

  PostDashboardResponse({this.sales, this.cash, this.cashLeft, this.bankIn, this.wastage, this.credit, this.onlinebank, this.tng, this.cheque, this.productsold, this.productfoc, this.trip});

  PostDashboardResponse.fromJson(Map<String, dynamic> json) {
    sales = json['sales'];
    cash = json['cash'];
    cashLeft = json['cash_left'];
    bankIn = json['bank_in'];
    if (json['wastage'] != null) {
      wastage = <Wastage>[];
      json['wastage'].forEach((v) {
        wastage!.add(new Wastage.fromJson(v));
      });
    }
    credit = json['credit'];
    onlinebank = json['onlinebank'];
    tng = json['tng'];
    cheque = json['cheque'];
    productsold = json['productsold'] != null ? new Productsold.fromJson(json['productsold']) : null;
    productfoc = json['productfoc'] != null ? new Productfoc.fromJson(json['productfoc']) : null;
    if (json['trip'] != null) {
      trip = <Trip>[];
      json['trip'].forEach((v) {
        trip!.add(new Trip.fromJson(v));
      });
    }


    if (json['stock'] != null) {
      stock = <Wastage>[];
      json['stock'].forEach((v) {
        stock!.add(new Wastage.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sales'] = this.sales;
    data['cash'] = this.cash;
    data['cash_left'] = this.cashLeft;
    data['bank_in'] = this.bankIn;
    if (this.wastage != null) {
      data['wastage'] = this.wastage!.map((v) => v.toJson()).toList();
    }
    data['credit'] = this.credit;
    data['onlinebank'] = this.onlinebank;
    data['tng'] = this.tng;
    data['cheque'] = this.cheque;
    if (this.productsold != null) {
      data['productsold'] = this.productsold!.toJson();
    }
    if (this.productfoc != null) {
      data['productfoc'] = this.productfoc!.toJson();
    }
    if (this.trip != null) {
      data['trip'] = this.trip!.map((v) => v.toJson()).toList();
    }
    if (this.stock != null) {
      data['stock'] = this.stock!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Wastage {
  String? name;
  num? quantity;

  Wastage({this.name, this.quantity});

  Wastage.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    quantity = json['quantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['quantity'] = this.quantity;
    return data;
  }
}

class Productsold {
  num? totalQuantity;
  List<Details>? details;

  Productsold({this.totalQuantity, this.details});

  Productsold.fromJson(Map<String, dynamic> json) {
    totalQuantity = json['total_quantity'];
    if (json['details'] != null) {
      details = <Details>[];
      json['details'].forEach((v) {
        details!.add(new Details.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_quantity'] = this.totalQuantity;
    if (this.details != null) {
      data['details'] = this.details!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Details {
  String? name;
  String? quantity;
  num? price;

  Details({this.name, this.quantity, this.price});

  Details.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    quantity = json['quantity'];
    price = json['price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['quantity'] = this.quantity;
    data['price'] = this.price;
    return data;
  }
}

class Productfoc {
  num? totalQuantity;

  // List<Null>? details;

  Productfoc({
    this.totalQuantity,
    // this.details,
  });

  Productfoc.fromJson(Map<String, dynamic> json) {
    totalQuantity = json['total_quantity'];
    // if (json['details'] != null) {
    //   details = <Null>[];
    //   json['details'].forEach((v) {
    //     details!.add(new Null.fromJson(v));
    //   });
    // }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_quantity'] = this.totalQuantity;
    // if (this.details != null) {
    //   data['details'] = this.details!.map((v) => v.toJson()).toList();
    // }
    return data;
  }
}

class Trip {
  num? id;
  String? driverName;
  String? kelindanName;
  String? lorryno;

  Trip({this.id, this.driverName, this.kelindanName, this.lorryno});

  Trip.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    driverName = json['driver_name'];
    kelindanName = json['kelindan_name'];
    lorryno = json['lorryno'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['driver_name'] = this.driverName;
    data['kelindan_name'] = this.kelindanName;
    data['lorryno'] = this.lorryno;
    return data;
  }
}
