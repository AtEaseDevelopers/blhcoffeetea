import 'package:flutter/material.dart';

enum TripStatus {
  newTrip,
  inProgress,
  completed,
  cancelled,
  unknown,
}

extension TripStatusExtension on TripStatus {
  static TripStatus parse(num? status) {
    // if (status == 0) return TripStatus.newTrip;
    if (status == 0 || status == 1) return TripStatus.inProgress;
    if (status == 8) return TripStatus.completed;
    if (status == 9) return TripStatus.cancelled;
    return TripStatus.unknown;
  }

  String get name {
    switch (this) {
      case TripStatus.newTrip:
        return "New";
      case TripStatus.inProgress:
        return "Pending";
      case TripStatus.completed:
        return "Completed";
      case TripStatus.cancelled:
        return "Cancelled";
      case TripStatus.unknown:
        return "";
    }
  }

  Color get color {
    switch (this) {
      case TripStatus.newTrip:
        return Colors.blue;
      case TripStatus.inProgress:
        return Colors.orange;
      case TripStatus.completed:
        return Colors.green;
      case TripStatus.cancelled:
        return Colors.red;
      case TripStatus.unknown:
        return Colors.black;
    }
  }
}
