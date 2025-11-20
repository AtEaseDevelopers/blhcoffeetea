import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/widget/consumer.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/keyboard.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:ice/domain/model/trip.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/page/customer_credit_list_page.dart';
import 'package:ice/presentation%20/page/task_transfer_page.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/bottom_safearea.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/viewmodel/trip_viewmodel.dart';

class TaskTransferSelectCustomerPage extends StatelessWidget {
  const TaskTransferSelectCustomerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return UIKeyboard(
      child: Scaffold(
        body: Column(
          children: [
            AppBarPanel(title: "Select Customer"),
            Expanded(
              child: CustomerPanel(),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerPanel extends StatelessWidget {
  const CustomerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return TripScope(
      onBindReady: (model) {
        model.refreshTrips();
      },
      child: (model) {
        return ViewStatePresenter.noWrap(
          viewState: model.trips,
          onData: (trips) {
            return Stack(
              children: [
                FilteredCustomerPanel(
                    tripList: trips,
                ),
                Positioned(
                  bottom: 0.0,
                  left: 0.0,
                  right: 0.0,
                  child: ActionButton(),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class FilteredCustomerPanel extends StatefulWidget {
  const FilteredCustomerPanel({super.key, required this.tripList});

  final TripList tripList;

  @override
  State<FilteredCustomerPanel> createState() => _FilteredCustomerPanelState();
}

class _FilteredCustomerPanelState extends State<FilteredCustomerPanel> {
  final TextEditingController controller = TextEditingController();

  List<Trip> trips = [];

  @override
  void initState() {
    super.initState();
    trips = widget.tripList.trips;
    controller.addListener(onTextChanged);
  }

  @override
  void dispose() {
    controller.removeListener(onTextChanged);
    super.dispose();
  }

  void onTextChanged() {
    String text = controller.text;
    setState(() {
      trips = widget.tripList.trips.where((e) => e.company.name.toLowerCase().contains(text.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchPanel(controller: controller),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 86.0),
            children: trips.map((e) => CustomerItem(trip: e)).toList(),
          ),
        ),
      ],
    );
  }
}

class CustomerItem extends StatelessWidget {
  final Trip trip;

  const CustomerItem({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return UIConsumer<TaskTransferViewModel>(
      builder: (context, model) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          color: context.color.surface,
          child: Row(
            children: [
              UIText.text(text: trip.company.name),
              const Spacer(),
              Checkbox(
                value: model.isTripSelected(trip),
                onChanged: (flag) {
                  if (flag == true) {
                    model.selectTrip(trip);
                  } else {
                    model.unselectTrip(trip);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: BottomSafeArea(
        child: CustomButton(
          name: "Task Transfer",
          onTap: () {
            utils.navigation.pushNamed(context, name: PageName.task_transfer_review.name);
          },
        ),
      ),
    );
  }
}
