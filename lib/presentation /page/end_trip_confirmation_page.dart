import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/route_manager.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/dialog/button_dialog.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/keyboard.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:flutter_one/ui/widget/to_review/textfield.dart';
import 'package:ice/domain/model/result.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/page/select_wastage_page.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/bottom_safearea.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/viewmodel/trip_viewmodel.dart';

class EndTripConfirmationPage extends StatelessWidget {
  const EndTripConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return UIKeyboard(
      child: Scaffold(
        body: Column(
          children: [
            AppBarPanel(title: "Wastage Confirmation"),
            WastageSummaryPanel(),
            const Spacer(),
            ActionButton(),
          ],
        ),
      ),
    );
  }
}

class WastageSummaryPanel extends StatelessWidget {
  const WastageSummaryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return UIBindModel<EndTripViewModel>(
      child: (model) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  UIText.text(text: "Wastage Summary", textStyle: context.textStyle.bold),
                  UIButton.transparent(
                    onTap: () {
                      utils.navigation.back(context);
                    },
                    child: UIText.text(
                      text: "Edit",
                      textStyle: context.textStyle.bold.copyWith(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
            ...model.inventoryController.selectedInventories.keys.map(
              (e) => Column(
                children: [
                  Container(
                    color: context.color.surface,
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        UIText.text(text: e.name),
                        const Spacer(),
                        UIText.text(
                          text: "${model.inventoryController.selectedQtyByInventory(e)}x",
                        )
                      ],
                    ),
                  ),
                  Container(
                    height: 1.0,
                    width: double.infinity,
                    color: context.color.border.withAlpha(50),
                  ),
                ],
              ),
            ),
            Container(
              color: context.color.surface,
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  UIText.text(text: "Total: "),
                  UIButton.transparent(
                    onTap: () {
                      utils.navigation.back(context);
                    },
                    child: UIText.text(
                      text: model.inventoryController.totalItems.toString(),
                      textStyle: context.textStyle.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 1.0,
              width: double.infinity,
              color: context.color.border.withAlpha(50),
            ),
            Container(
              color: context.color.surface,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UIText.text(text: "Cash left (RM):"),
                  const SizedBox(height: 8.0),
                  UITextField.currency(
                    backgroundColor: context.color.border.withAlpha(40),
                    currencyController: CurrencyTextEditingController(Decimal.value(0)),
                    contentPadding: const EdgeInsets.all(12.0),
                    enabledInputBorder: OutlineInputBorder(borderSide: BorderSide(color: context.color.border)),
                    focusedInputBorder: OutlineInputBorder(borderSide: BorderSide(color: context.color.primary)),
                  ),
                ],
              ),
            )
          ],
        );
      },
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return UIBindModel<EndTripViewModel>(
      child: (model) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          color: context.color.surface,
          child: BottomSafeArea(
            child: Row(
              children: [
                Expanded(
                  child: UIButton.border(
                    padding: const EdgeInsets.all(16.0),
                    onTap: () {
                      utils.navigation.back(context);
                    },
                    radius: BorderRadius.circular(50.0),
                    child: UIText.text(
                      text: "Cancel",
                      textStyle: context.textStyle.regular.copyWith(color: context.color.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: CustomButton(
                    name: "Confirm",
                    onTap: () {
                      utils.dialog.showDialogWithChild(
                        child: UIDialog.dualButton(
                          title: "End Trip Confirmation",
                          message: "Please confirm all the details before end trip.",
                          positive: "Confirm",
                          negative: "Cancel",
                          onPositive: () async {
                            Result result = await model.endTrip();
                            if (result.isSuccess) {
                              utils.dialog.showDialogWithChild(
                                child: TripScope(
                                  child: (model) {
                                    model.checkIsTripStarted();
                                    return UIDialog.singleButton(
                                      message: result.message,
                                      action: "OK",
                                      onAction: () async {
                                        router.goNamed(name: PageName.dashboard.name);
                                      },
                                    );
                                  },
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
