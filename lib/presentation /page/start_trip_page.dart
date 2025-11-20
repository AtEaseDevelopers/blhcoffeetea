import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/dependency/viewmodel_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/dialog/button_dialog.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:flutter_one/ui/widget/to_review/textfield.dart';
import 'package:ice/domain/enum/app_type.dart';
import 'package:ice/domain/model/kelindan.dart';
import 'package:ice/domain/model/lorry.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/extension/utility_extension.dart';
import 'package:ice/extension/viewmodel_extension.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/bottom_safearea.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/presentation%20/widget/selection_dialog.dart';
import 'package:ice/viewmodel/trip_viewmodel.dart';

class StartTripPage extends StatelessWidget {
  const StartTripPage({super.key});

  @override
  Widget build(BuildContext context) {
    return UIProvider<StartTripViewModel>(
      viewModel: StartTripViewModel(),
      child: (model) {
        return Scaffold(
          body: Column(
            children: [
              AppBarPanel(title: "Driver Info"),
              Container(
                padding: const EdgeInsets.all(24.0),
                color: context.color.surface,
                child: Column(
                  children: [
                    LorryPanel(),
                    const SizedBox(height: 36.0),
                    //KelintanPanel(),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: BottomSafeArea(
                  child: CustomButton(
                    name: "Confirm",
                    onTap: () async {
                      bool success = await model.startTrip();
                      if (success) {
                        utils.navigation.back(context);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LorryPanel extends StatelessWidget {
  const LorryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return TripScope(
      onBindReady: (model) {
        model.refreshLorries();
      },
      child: (model) {
        return ViewStatePresenter.noWrap(
          viewState: model.lorries,
          onData: (lorries) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UIText.text(text: utils.environment.isOneOfTheApp([AppType.abice]) ? "Team" : "Lorry"),
                const SizedBox(height: 12.0),
                UIBindModel<StartTripViewModel>(
                  child: (model) {
                    return UITextField.selection(
                      hint: "Select",
                      inputTextStyle: context.textStyle.regular,
                      controller: model._lorryCtrl,
                      contentPadding: const EdgeInsets.symmetric(vertical: 6.0),
                      onSelection: () {
                        utils.dialog.showBottomSheetWithChild(
                          canDismiss: true,
                          child: SelectionDialog(
                            items: lorries,
                            builder: (lorry) {
                              return SelectionItem(name: lorry.lorryName);
                            },
                            onSelected: (item) {
                              model.selectLorry(item);
                            },
                            filterKeyword: (item) => item.lorryName,
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class KelintanPanel extends StatelessWidget {
  const KelintanPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return TripScope(
      onBindReady: (model) {
        model.getKelindans();
      },
      child: (model) {
        return ViewStatePresenter.noWrap(
          viewState: model.kelindans,
          onData: (kelindans) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UIText.text(text: utils.environment.isOneOfTheApp([AppType.abice]) ? "Driver" : "Kelindan"),
                const SizedBox(height: 12.0),
                UIBindModel<StartTripViewModel>(
                  child: (model) {
                    return UITextField.selection(
                      hint: "Select",
                      inputTextStyle: context.textStyle.regular,
                      controller: model._kelindanCtrl,
                      contentPadding: const EdgeInsets.symmetric(vertical: 6.0),
                      onSelection: () {
                        utils.dialog.showBottomSheetWithChild(
                          canDismiss: true,
                          child: SelectionDialog(
                            filterKeyword: (item) => item.name,
                            items: kelindans,
                            builder: (kelindan) {
                              return SelectionItem(name: kelindan.name);
                            },
                            onSelected: (item) {
                              model.selectKelindan(item);
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class StartTripViewModel extends ViewModel {
  final TextEditingController _lorryCtrl = TextEditingController();
  final TextEditingController _kelindanCtrl = TextEditingController();

  Lorry? _selectedLorry;
  Kelindan? _selectedKelindan;

  Future<void> selectLorry(Lorry lorry) async {
    _selectedLorry = lorry;
    _lorryCtrl.text = lorry.lorryName;
  }

  Future<void> selectKelindan(Kelindan kelindan) async {
    _selectedKelindan = kelindan;
    _kelindanCtrl.text = kelindan.name;
  }

  Future<bool> startTrip() async {
    try {
      if (_selectedLorry == null) {
        utils.dialog.showDialogWithChild(
          child: UIDialog.singleButton(message: "Please select all required field.", action: "OK"),
        );
        return false;
      }
      isBusy(true);
      bool success = await services.delivery.startTrip(_selectedLorry?.id ?? "", _selectedKelindan?.id ?? "0");

      if (success) {
        viewModels.inventory.refreshInventories();
        viewModels.trip.refreshTrips();
      }

      isBusy(false);
      return success;
    } catch (error) {
      isBusy(false);
      utils.httpError.handleError(error);
    }
    return false;
  }
}
