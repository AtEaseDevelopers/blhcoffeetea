import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum PaymentMethod { cash, credit, ewallet, online, cheque }

extension PaymentMethodExtension on PaymentMethod {
  static PaymentMethod parse(String type) {
    Map<String, PaymentMethod> methods = {
      "1": PaymentMethod.cash,
      "2": PaymentMethod.credit,
      "3": PaymentMethod.ewallet,
      "4": PaymentMethod.online,
      "5": PaymentMethod.cheque,
    };
    return methods[type]!;
  }

  String get typeId {
    switch (this) {
      case PaymentMethod.cash:
        return "1";
      case PaymentMethod.credit:
        return "2";
      case PaymentMethod.ewallet:
        return "4";
      case PaymentMethod.online:
        return "3";
      case PaymentMethod.cheque:
        return "5";
    }
  }

  String get name {
    switch (this) {
      case PaymentMethod.cash:
        return "Cash";
      case PaymentMethod.credit:
        return "Credit";
      case PaymentMethod.ewallet:
        return "E-wallet";
      case PaymentMethod.online:
        return "Online Banking";
      case PaymentMethod.cheque:
        return "Cheque";
    }
  }

  String get assetPath {
    switch (this) {
      case PaymentMethod.cash:
        return "assets/images/cash.png";
      case PaymentMethod.credit:
        return "assets/images/tag.png";
      case PaymentMethod.ewallet:
        return "assets/images/tng.png";
      case PaymentMethod.online:
        return "assets/images/bankin.png";
      case PaymentMethod.cheque:
        return "assets/images/cheque.png";
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.cash:
        return Icons.wallet;
      case PaymentMethod.credit:
        return Icons.credit_card;
      case PaymentMethod.ewallet:
        return Icons.wallet;
      case PaymentMethod.online:
        return Icons.book_online;
      case PaymentMethod.cheque:
        return Icons.local_post_office;
    }
  }
}
