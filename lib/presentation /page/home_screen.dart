import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/presenter/data_state_presenter.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/grid_layout.dart';
import 'package:flutter_one/ui/widget/image_view.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:ice/domain/model/account.dart';
import 'package:ice/domain/model/statistic.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/widget/empty_box_logo.dart';
import 'package:ice/presentation%20/widget/empty_logo.dart';
import 'package:ice/presentation%20/widget/error_logo.dart';
import 'package:ice/presentation%20/widget/pending_logo.dart';
import 'package:ice/presentation%20/widget/success_logo.dart';
import 'package:ice/viewmodel/statistic_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UIBindModel<StatisticViewModel>(
      child: (model) {
        return Column(
          children: [
            HeaderPanel(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await model.refreshTripSummary();
                },
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    StatisticPanel(),
                    FunctionPanel(),
                    const SizedBox(height: 12.0),
                    VersionPanel(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class FunctionPanel extends StatelessWidget {
  const FunctionPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: UIGridLayout(
        column: 4,
        spacing: 16.0,
        runSpacing: 16.0,
        children: [
          FunctionItem(
            assetPath: "assets/images/task-transfer.png",
            name: "Task Transfer",
            onTap: () {
              utils.navigation.pushNamed(context, name: PageName.task_transfer.name);
            },
          ),
          FunctionItem(
            assetPath: "assets/images/stock.png",
            name: "Stock Transfer",
            onTap: () {
              utils.navigation.pushNamed(context, name: PageName.stock_transfer.name);
            },
          ),
          FunctionItem(
            assetPath: "assets/images/tag.png",
            name: "Credit Note",
            onTap: () {
              utils.navigation.pushNamed(context, name: PageName.credit_note.name);
            },
          ),
          FunctionItem(
            assetPath: "assets/images/summary.png",
            name: "End Trip Summary",
            onTap: () {
              utils.navigation.pushNamed(context, name: PageName.end_trip_summary.name);
            },
          ),
          FunctionItem(
            assetPath: "assets/images/lorry.png",
            name: "Pending Orders",
            onTap: () {
              utils.navigation.pushNamed(context, name: PageName.pending_order.name);
            },
          ),
        ],
      ),
    );
  }
}

class FunctionItem extends StatelessWidget {
  final String assetPath;
  final String name;
  final Function onTap;

  const FunctionItem({super.key, required this.name, required this.onTap, required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return UIButton.transparent(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ColorFiltered(
            colorFilter: ColorFilter.mode(context.color.primary, BlendMode.srcIn),
            child: UIImageView.asset(
              width: 36.0,
              height: 36.0,
              assetPath: assetPath,
            ),
          ),
          const SizedBox(height: 4.0),
          UIText.text(
            text: name,
            textAlign: TextAlign.center,
            textStyle: context.textStyle.regular.copyWith(fontSize: 12.0),
          ),
        ],
      ),
    );
  }
}

class HeaderPanel extends StatelessWidget {
  const HeaderPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return UIProvider<ProfileViewModel>(
      viewModel: ProfileViewModel(),
      onBindReady: (model) {
        model.getAccountInfo();
      },
      child: (model) {
        return SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: DataStatePresenter(
                    state: model.account,
                    onData: (account) {
                      return UIText.text(
                        text: "Hi, ${account?.name ?? ""}",
                        textStyle: context.textStyle.bold.copyWith(fontSize: 18.0),
                      );
                    },
                  ),
                ),
                LogoutButton(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return UIBindModel<ProfileViewModel>(
      child: (model) {
        return UIButton.transparent(
          onTap: () async {
            await model.logout();
            utils.navigation.goNamed(context, name: PageName.login.name);
          },
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Icon(
                Icons.logout,
                color: context.color.primary,
              ),
              const SizedBox(height: 4.0),
              UIText.text(
                text: "Logout",
                textStyle: context.textStyle.regular.copyWith(fontSize: 12.0),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProfileViewModel extends ViewModel {
  final ViewState<Account> account = ViewState();

  Future<void> getAccountInfo() async {
    try {
      account.onBusy();
      account.onData(await services.authenticate.getAccountInfo());
    } catch (error) {
      account.onError(exception: error);
    }
  }

  Future<bool> logout() async {
    try {
      isBusy(true);
      await services.authenticate.logout();
      isBusy(false);
    } catch (error) {
      isBusy(false);
    }

    return true;
  }
}

class StatisticPanel extends StatelessWidget {
  const StatisticPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return StatisticScope(
      onBindReady: (model) {
        model.refreshTripSummary();
      },
      child: (model) {
        return DataStatePresenter(
          state: model.tripSummary,
          onData: (tripSummary) {
            if (tripSummary == null) {
              return Container();
            }
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: UIGridLayout(
                column: 2,
                spacing: 16.0,
                runSpacing: 16.0,
                children: [
                  StatisticItem(
                    assetPath: "assets/images/shopping-cart.png",
                    label: "Sales (RM)",
                    value: tripSummary.sales.toString(),
                    colorBackground: Colors.purple,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/dollar.png",
                    label: "Payment Collected (RM)",
                    value: tripSummary.cash.toString(),
                    colorBackground: Colors.green,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/stock.png",
                    label: "Product Sold",
                    value: tripSummary.totalProductSold.toString(),
                    colorBackground: Colors.orange,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/shopping-cart.png",
                    label: "Credit Note (RM)",
                    value: tripSummary.credit.toString(),
                    colorBackground: Colors.pink,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/bankin.png",
                    label: "Bank In (RM)",
                    value: tripSummary.bankIn.toString(),
                    colorBackground: Colors.blue,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/dollar.png",
                    label: "Cash Left (RM)",
                    value: tripSummary.cashLeft.toString(),
                    colorBackground: Colors.red,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/dollar.png",
                    label: "TNG (RM)",
                    value: tripSummary.ewallet.toString(),
                    colorBackground: Colors.black,
                  ),
                  StatisticItem(
                    assetPath: "assets/images/cheque.png",
                    label: "Cheque (RM)",
                    value: tripSummary.cheque.toString(),
                    colorBackground: Colors.brown,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class StatisticItem extends StatelessWidget {
  final String label;
  final String value;
  final String assetPath;
  final Color colorBackground;

  const StatisticItem({
    super.key,
    required this.label,
    required this.value,
    required this.assetPath,
    required this.colorBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120.0,
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: colorBackground,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorFiltered(
                colorFilter: ColorFilter.mode(context.color.onPrimary, BlendMode.srcIn),
                child: UIImageView.asset(
                  width: 24.0,
                  height: 24.0,
                  assetPath: assetPath,
                ),
              ),
              const SizedBox(width: 12.0),
              UIText.text(
                text: value,
                textStyle: context.textStyle.bold.copyWith(fontSize: 20.0, color: context.color.onPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          UIText.text(
            text: label,
            textStyle: context.textStyle.regular.copyWith(
              color: context.color.onPrimary,
              fontSize: 14.0,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class VersionPanel extends StatelessWidget {
  const VersionPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FutureBuilder(
          future: utils.device.versionName,
          builder: (context, snapshot) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: UIText.text(
                text: "v${snapshot.data ?? ""}",
                textStyle: context.textStyle.regular.copyWith(color: Colors.grey),
              ),
            );
          },
        ),
      ],
    );
  }
}
