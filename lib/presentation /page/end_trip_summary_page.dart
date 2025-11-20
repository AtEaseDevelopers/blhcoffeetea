import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:ice/domain/enum/app_type.dart';
import 'package:ice/domain/model/trip_summary.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/extension/utility_extension.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/presentation%20/widget/error_state_widget.dart';
import 'package:ice/viewmodel/statistic_viewmodel.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class EndTripSummaryPage extends StatefulWidget {
  const EndTripSummaryPage({super.key});

  @override
  State<EndTripSummaryPage> createState() => _EndTripSummaryPageState();
}

class _EndTripSummaryPageState extends State<EndTripSummaryPage> {
  ScreenshotController controller = ScreenshotController();
  GlobalKey _listViewKey = GlobalKey();

  Widget myScreenshotWidget(TripSummary summary) {
    return Builder(
      builder: (context) {
        return Container(
          width: utils.screen.screenWidth,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: context.color.background,
          ),

          ///
          /// Note: Do not use Scrolling widget, instead place your children in Column.
          ///
          /// Do not use widgets like 'Expanded','Flexible',or 'Spacer'
          ///
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SalePanel(
                summary: summary,
              ),
              const SizedBox(height: 20.0),
              ProductPanel(
                summary: summary,
              ),
              const SizedBox(height: 20.0),
              TripInfoPanel(
                summary: summary,
              ),
              WastagePanel(
                summary: summary,
              ),
              const SizedBox(height: 20.0),
              StockBalancePanel(
                summary: summary,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StatisticScope(
      onBindReady: (model) {
        model.refreshTripSummary();
      },
      child: (model) {
        return Scaffold(
          body: Column(
            children: [
              AppBarPanel(title: "End Trip Summary"),
              Expanded(
                child: ViewStatePresenter.noWrap(
                  viewState: model.tripSummary,
                  onError: (state) {
                    return ErrorStateWidget(state: state);
                  },
                  onData: (tripSummary) {
                    return Column(
                      children: [
                        Expanded(
                          child: Container(
                            color: context.color.background,
                            child: ListView(
                              padding: const EdgeInsets.all(16.0),
                              children: [
                                SalePanel(
                                  summary: tripSummary,
                                ),
                                const SizedBox(height: 20.0),
                                ProductPanel(
                                  summary: tripSummary,
                                ),
                                const SizedBox(height: 20.0),
                                TripInfoPanel(
                                  summary: tripSummary,
                                ),
                                WastagePanel(
                                  summary: tripSummary,
                                ),
                                const SizedBox(height: 20.0),
                                StockBalancePanel(
                                  summary: tripSummary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: CustomButton(
                            name: "Share",
                            onTap: () async {
                              Uint8List image = await controller.captureFromLongWidget(
                                InheritedTheme.captureAll(
                                  context,
                                  UIProvider<StatisticViewModel>(
                                    child: (model) {
                                      return Material(
                                        child: myScreenshotWidget(tripSummary),
                                      );
                                    },
                                  ),
                                ),
                                delay: Duration(milliseconds: 500),
                                context: context,
                              );

                              File? file = await utils.files.createCachedFile(fileName: "${DateTime.now()}.jpg");
                              await utils.files.writeBytes(file: file, toWrite: image);
                              if (file != null) {
                                Share.shareXFiles([XFile(file.path)]);
                              }
                            },
                          ),
                        )
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SalePanel extends StatelessWidget {
  const SalePanel({super.key, required this.summary});

  final TripSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.color.surface,
        borderRadius: BorderRadius.circular(8.0),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: LabelValuePanel(label: "Total Sales", value: "RM ${summary.sales}")),
              Expanded(child: LabelValuePanel(label: "Cash Collected", value: "RM ${summary.cash}")),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: LabelValuePanel(label: "Credit Note", value: "RM ${summary.credit}")),
              Expanded(child: LabelValuePanel(label: "Total Product Sold", value: "${summary.totalProductSold}")),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: LabelValuePanel(label: "Bank In", value: "RM ${summary.bankIn}")),
              Expanded(child: LabelValuePanel(label: "Cash Left", value: "${summary.cashLeft}")),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: LabelValuePanel(label: "TNG", value: "RM ${summary.ewallet}")),
              Expanded(child: LabelValuePanel(label: "Cheque", value: "${summary.cheque}")),
            ],
          )
        ],
      ),
    );
  }
}

class ProductPanel extends StatelessWidget {
  const ProductPanel({super.key, required this.summary});

  final TripSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.inventorySold.isEmpty) {
      return Container();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          child: UIText.text(text: "Products", textStyle: context.textStyle.regular.copyWith(fontSize: 18.0, color: context.color.primary)),
        ),
        const SizedBox(height: 8.0),
        Container(
          decoration: BoxDecoration(
            color: context.color.surface,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: context.color.primary),
                      ),
                      padding: const EdgeInsets.all(4.0),
                      child: UIText.text(text: "${summary.inventorySold.elementAt(index).unit}x"),
                    ),
                    const SizedBox(width: 6.0),
                    UIText.text(text: summary.inventorySold.elementAt(index).name),
                  ],
                ),
              );
            },
            separatorBuilder: (context, index) {
              return Container(
                height: 1.0,
                width: double.infinity,
                color: context.color.border.withAlpha(50),
              );
            },
            itemCount: summary.inventorySold.length,
          ),
        ),
      ],
    );
  }
}

class TripInfoPanel extends StatelessWidget {
  const TripInfoPanel({super.key, required this.summary});

  final TripSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.tripInfo.isEmpty) {
      return Container();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          child: UIText.text(text: "Trip Info", textStyle: context.textStyle.regular.copyWith(fontSize: 18.0, color: context.color.primary)),
        ),
        const SizedBox(height: 8.0),
        ...summary.tripInfo.map(
          (e) => Container(
            margin: const EdgeInsets.only(bottom: 16.0),
            decoration: BoxDecoration(
              color: context.color.surface,
              borderRadius: BorderRadius.circular(8.0),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: LabelValuePanel(label: utils.environment.isOneOfTheApp([AppType.abice]) ? "Kelindan" : "Driver", value: e.driver)),
                    Expanded(child: LabelValuePanel(label: utils.environment.isOneOfTheApp([AppType.abice]) ? "Driver" : "Kelindan", value: e.kelindan)),
                  ],
                ),
                const SizedBox(height: 16.0),
                Row(
                  children: [
                    LabelValuePanel(label: "Lorry No", value: e.lorryNo),
                  ],
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class LabelValuePanel extends StatelessWidget {
  const LabelValuePanel({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UIText.text(
          text: label,
          textStyle: context.textStyle.regular.copyWith(color: Colors.blue),
        ),
        const SizedBox(height: 4.0),
        UIText.text(text: value),
      ],
    );
  }
}

class WastagePanel extends StatelessWidget {
  const WastagePanel({super.key, required this.summary});

  final TripSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.wastageList.isEmpty) {
      return Container();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          child: UIText.text(text: "Wastage", textStyle: context.textStyle.regular.copyWith(fontSize: 18.0, color: context.color.primary)),
        ),
        const SizedBox(height: 8.0),
        Container(
          decoration: BoxDecoration(
            color: context.color.surface,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: UIText.text(text: summary.wastageList.elementAt(index).name),
                    ),
                    const SizedBox(width: 16.0),
                    UIText.text(text: "${summary.wastageList.elementAt(index).unit}"),
                  ],
                ),
              );
            },
            separatorBuilder: (context, index) {
              return Container(
                height: 1.0,
                width: double.infinity,
                color: context.color.border.withAlpha(50),
              );
            },
            itemCount: summary.wastageList.length,
          ),
        ),
      ],
    );
  }
}

class StockBalancePanel extends StatelessWidget {
  const StockBalancePanel({super.key, required this.summary});

  final TripSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.inventoryBalance.isEmpty) {
      return Container();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          child: UIText.text(text: "Stock Balance", textStyle: context.textStyle.regular.copyWith(fontSize: 18.0, color: context.color.primary)),
        ),
        const SizedBox(height: 8.0),
        Container(
          decoration: BoxDecoration(
            color: context.color.surface,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: UIText.text(text: summary.inventoryBalance.elementAt(index).name),
                    ),
                    const SizedBox(width: 16.0),
                    UIText.text(text: "${summary.inventoryBalance.elementAt(index).quantity}"),
                  ],
                ),
              );
            },
            separatorBuilder: (context, index) {
              return Container(
                height: 1.0,
                width: double.infinity,
                color: context.color.border.withAlpha(50),
              );
            },
            itemCount: summary.inventoryBalance.length,
          ),
        ),
      ],
    );
  }
}
