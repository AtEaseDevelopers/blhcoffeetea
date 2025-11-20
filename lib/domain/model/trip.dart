import 'package:ice/domain/enum/status.dart';
import 'package:ice/domain/enum/trip_status.dart';
import 'package:ice/domain/model/company.dart';
import 'package:ice/domain/model/price.dart';

class TripList {
  final List<Trip> trips;

  double get progress {
    int jobCompleted = trips.where((e) => e.status == TripStatus.completed).length;
    int totalJob = trips.length;
    return jobCompleted / totalJob;
  }

  TripList({required this.trips});
}

class Trip {
  final String id;
  final Company company;
  final TripStatus status;
  final List<InventoryPrice> inventoryPrice;

  Trip({
    required this.id,
    required this.company,
    required this.status,
    required this.inventoryPrice,
  });

  Trip copyWith({TripStatus? status}) {
    return Trip(
      id: id,
      company: company,
      status: status ?? this.status,
      inventoryPrice: inventoryPrice,
    );
  }
}
