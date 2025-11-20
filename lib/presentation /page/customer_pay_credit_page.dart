

import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/presenter/data_state_presenter.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/image_view.dart';
import 'package:flutter_one/ui/widget/keyboard.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:flutter_one/ui/widget/to_review/textfield.dart';
import 'package:ice/domain/enum/payment_method.dart';
import 'package:ice/domain/model/company.dart';
import 'package:ice/domain/model/result.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/page/customer_credit_list_page.dart';
import 'package:ice/presentation%20/page/order_confirmation_page.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/bottom_safearea.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/viewmodel/credit_note_viewmodel.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class CustomerPayCreditPage extends StatefulWidget {
  const CustomerPayCreditPage({super.key, required this.company});

  final Company company;

  @override
  State<CustomerPayCreditPage> createState() => _CustomerPayCreditPageState();
}

class _CustomerPayCreditPageState extends State<CustomerPayCreditPage> {
  // Hold a single instance to avoid rebuild-fetch loops
  final PayCreditViewModel _payCreditViewModel = PayCreditViewModel();
  final CurrencyTextEditingController controller = CurrencyTextEditingController(Decimal.value(0));
  // Selected invoice IDs for multi-select
  final List<String> _selectedInvoiceIds = [];
  double _selectedInvoicesTotal = 0.0;

  @override
  void initState() {
    super.initState();
    // load payment methods once
    _payCreditViewModel.getAvailablePaymentMethod();
  }

  @override
  Widget build(BuildContext context) {
    return UIProvider<PayCreditViewModel>(
      viewModel: _payCreditViewModel,
      child: (model) {
        return CreditNoteScope(
          onBindReady: (creditModel) {
            creditModel.getCompanyDetails();
          },
          child: (creditModel) => UIKeyboard(
            child: Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          AppBarPanel(title: "Pay Credit"),
                          SummaryPanel(company: widget.company),
                          // Invoice multi-select dropdown and total
                          Builder(
                            builder: (context) {
                              final rawList = creditModel.companyTransactionList.data ?? <CompanyTransaction>[];
                              final invoices = rawList.where((t) => t.type== TransactionType.invoice).toList();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                    child: MultiSelectDialogField<CompanyTransaction>(
                                      items: invoices
                                          .map((inv) => MultiSelectItem<CompanyTransaction>(
                                              inv, '${inv.name} - RM ${inv.amount}'))
                                          .toList(),
                                      initialValue: invoices
                                          .where((inv) => _selectedInvoiceIds.contains(inv.id.toString()))
                                          .toList(),
                                      title: const Text('Select Invoices'),
                                      buttonText: const Text('Select Invoices'),
                                      selectedColor: context.color.primary,
                                      listType: MultiSelectListType.LIST,
                                      onConfirm: (List<CompanyTransaction> selected) {
                                        setState(() {
                                          _selectedInvoiceIds
                                            ..clear()
                                            ..addAll(selected.map((inv) => inv.id.toString()));
                                          _selectedInvoicesTotal = selected.fold(
                                              0.0,
                                              (sum, inv) =>
                                                  sum + double.parse(inv.amount.toString().replaceAll(',', '')));
 controller.currency = Decimal.value(_selectedInvoicesTotal);                                        });
                                      },
                                      chipDisplay: MultiSelectChipDisplay(
                                        onTap: (value) {
                                          final inv = value as CompanyTransaction;
                                          setState(() {
                                            _selectedInvoiceIds.remove(inv.id.toString());
                                            _selectedInvoicesTotal = invoices
                                                .where((i) => _selectedInvoiceIds.contains(i.id.toString()))
                                                .fold(
                                                    0.0,
                                                    (sum, i) => sum +
                                                        double.parse(i.amount.toString().replaceAll(',', '')));
 controller.currency = Decimal.value(_selectedInvoicesTotal);                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 8.0),
                                    child: UIText.text(text: 'Total Selected: ${_selectedInvoicesTotal.toStringAsFixed(2)}'),
                                  ),
                                  PaymentInfoPanel(controller: controller),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Fixed footer with action button
                  CreditNoteScope(
                    child: (creditModel2) {
                      return ActionButton(
                        onConfirm: () async {
                          Result result = await creditModel2.payCredit(
                            widget.company,
                            controller.decimal,
                            model.selectedPaymentMethod.data,
                            model.chequeCtrl.text,
                            _selectedInvoiceIds
                          );
                          if (result.isSuccess) {
                            utils.navigation.pushNamed(
                              context,
                              name: PageName.customer_credit_paid.name,
                              arguments: result,
                            );
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class SummaryPanel extends StatelessWidget {
  const SummaryPanel({super.key, required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.color.surface,
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          UIText.text(text: "Total"),
          UIText.text(
            text: company.credit.toString(),
            textStyle: context.textStyle.medium.copyWith(color: context.color.primary, fontSize: 18.0),
          ),
        ],
      ),
    );
  }
}

class PaymentInfoPanel extends StatelessWidget {
  const PaymentInfoPanel({super.key, required this.controller});

  final CurrencyTextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16.0, 32.0, 16.0, 16.0),
          child: UIText.text(
            text: "Payment Details",
            textStyle: context.textStyle.bold,
          ),
        ),
        PaymentMethodPanel(),
        Container(
          padding: const EdgeInsets.all(16.0),
          color: context.color.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UIText.text(text: "Paid Amount (RM)"),
              const SizedBox(height: 8.0),
              UITextField.currency(
                currencyController: controller,
                enabledInputBorder: OutlineInputBorder(borderSide: BorderSide(color: context.color.border)),
                focusedInputBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: context.color.primary),
                ),
                contentPadding: const EdgeInsets.all(12.0),
              ),
            ],
          ),
        )
      ],
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({super.key, required this.onConfirm});

  final Function onConfirm;

  @override
  Widget build(BuildContext context) {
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
                onTap: onConfirm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodPanel extends StatelessWidget {
  const PaymentMethodPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return UIBindModel<PayCreditViewModel>(
      // onBindReady: (model) {
      //   model.getAvailablePaymentMethod();
      // },
      child: (model) {
        return DataStatePresenter(
          state: model.paymentMethodList,
          onData: (list) {
            if (list == null || list.isEmpty) {
              return Container();
            }
            return DataStatePresenter(
              state: model.selectedPaymentMethod,
              onData: (method) {
                if (method == null) {
                  return Column(
                    children: [
                      UIButton.transparent(
                        onTap: () {
                          utils.dialog.showBottomSheetWithChild(
                            canDismiss: true,
                            child: PaymentMethodDialog(
                              paymentMethods: list,
                              onSelectMethod: (method) {
                                model.selectPaymentMethod(method);
                              },
                            ),
                          );
                        },
                        padding: EdgeInsets.zero,
                        child: Container(
                          color: context.color.surface,
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              UIImageView.asset(
                                width: 24.0,
                                height: 24.0,
                                assetPath: "assets/images/coin.png",
                              ),
                              const SizedBox(width: 4),
                              UIText.text(text: "Please select payment method"),
                              const Spacer(),
                              Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        height: 1.0,
                        width: double.infinity,
                        color: context.color.border.withAlpha(50),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    UIButton.transparent(
                      onTap: () {
                        utils.dialog.showBottomSheetWithChild(
                          canDismiss: true,
                          child: PaymentMethodDialog(
                            paymentMethods: list,
                            onSelectMethod: (method) {
                              model.selectPaymentMethod(method);
                            },
                          ),
                        );
                      },
                      padding: EdgeInsets.zero,
                      child: Container(
                        color: context.color.surface,
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            UIImageView.asset(
                              width: 24.0,
                              height: 24.0,
                              assetPath: method.assetPath,
                            ),
                            const SizedBox(width: 4.0),
                            UIText.text(text: method.name),
                            const Spacer(),
                            Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                    ChequeBox(),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class ChequeBox extends StatelessWidget {
  const ChequeBox({super.key});

  @override
  Widget build(BuildContext context) {
    return UIBindModel<PayCreditViewModel>(
      child: (model) {
        return DataStatePresenter(
          state: model.selectedPaymentMethod,
          onData: (method) {
            if (method == PaymentMethod.cheque) {
              return Container(
                color: context.color.surface,
                padding: const EdgeInsets.all(16.0),
                child: UITextField.general(
                  backgroundColor: context.color.surface,
                  contentPadding: const EdgeInsets.all(12.0),
                  controller: model.chequeCtrl,
                  hint: "Enter cheque no",
                  hintTextStyle: context.textStyle.hint,
                  enabledInputBorder: OutlineInputBorder(borderSide: BorderSide(color: context.color.border)),
                  focusedInputBorder: OutlineInputBorder(borderSide: BorderSide(color: context.color.primary)),
                ),
              );
            } else {
              return Container();
            }
          },
        );
      },
    );
  }
}

class PayCreditViewModel extends ViewModel {
  final ViewState<List<PaymentMethod>> paymentMethodList = ViewState();

  final ViewState<PaymentMethod> selectedPaymentMethod = ViewState();

  final TextEditingController chequeCtrl = TextEditingController();

  Future<void> selectPaymentMethod(PaymentMethod method) async {
    selectedPaymentMethod.onData(method);
  }

  Future<void> getAvailablePaymentMethod() async {
    try {
      paymentMethodList.onBusy();
      paymentMethodList.onData(await services.company.getAvailablePaymentMethod());
    } catch (error) {
      paymentMethodList.onError(exception: error);
    }
  }
}
