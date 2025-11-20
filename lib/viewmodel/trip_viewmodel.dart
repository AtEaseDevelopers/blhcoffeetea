import 'package:flutter/cupertino.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:ice/domain/enum/trip_status.dart';
import 'package:ice/domain/model/inventory.dart';
import 'package:ice/domain/model/kelindan.dart';
import 'package:ice/domain/model/lorry.dart';
import 'package:ice/domain/model/trip.dart';
import 'package:ice/extension/service_extension.dart';

class TripProvider extends StatelessWidget {
  final Widget child;

  const TripProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return UIProvider<TripViewModel>(
      onBindReady: (model) async {
        model.getLorries();
        model.getKelindans();
        await model.checkIsTripStarted();
        await model.getTrips();
      },
      child: (model) {
        return child;
      },
    );
  }
}

class TripScope extends StatelessWidget {
  final Widget Function(TripViewModel) child;
  final Function(TripViewModel)? onBindReady;

  const TripScope({super.key, required this.child, this.onBindReady});

  @override
  Widget build(BuildContext context) {
    return UIProvider<TripViewModel>(
      onBindReady: onBindReady,
      child: (model) {
        return child(model);
      },
    );
  }
}

class TripViewModel extends ViewModel {
  final PersistentViewState<TripList> trips = PersistentViewState();

  final PersistentViewState<bool> isTripStarted = PersistentViewState();

  final PersistentViewState<List<Lorry>> lorries = PersistentViewState();

  final PersistentViewState<List<Kelindan>> kelindans = PersistentViewState();

  TripViewModel() {
    trips.setup(
      fetchData: () => services.delivery.getListOfTrip(),
      isEmpty: (list) => list.trips.isEmpty,
    );

    isTripStarted.setup(
      fetchData: () => services.delivery.isTripStarted(),
    );

    lorries.setup(
      fetchData: () => services.delivery.getListOfLorry(),
    );

    kelindans.setup(
      fetchData: () => services.delivery.getListOfKelindan(),
    );
  }

  Future<void> checkIsTripStarted() async {
    await isTripStarted.refresh();
  }

  Future<void> getTrips() async {
    await trips.getData();
  }

  Future<void> refreshTrips() async {
    await trips.refresh();
  }

  Future<void> getLorries() async {
    await lorries.getData();
  }

  Future<void> refreshLorries() async {
    await lorries.refresh();
  }

  Future<void> getKelindans() async {
    await kelindans.getData();
  }

  Future<void> refrshKelindans() async {
    await kelindans.refresh();
  }

  Future<void> updateTripAfterDelivery(Trip trip) async {
    List<Trip> temps = trips.data?.trips ?? [];
    int index = temps.indexWhere((e) => e.id == trip.id);
    temps[index] = temps[index].copyWith(status: TripStatus.completed);
    trips.onData(TripList(trips: temps));
  }

  Future<void> clearCache() async {
    trips.onEmpty();
    isTripStarted.onEmpty();
    lorries.onEmpty();
    kelindans.onEmpty();
  }
}
