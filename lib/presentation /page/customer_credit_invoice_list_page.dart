import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:ice/domain/model/company.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/page/customer_credit_list_page.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/empty_box_logo.dart';
import 'package:ice/viewmodel/credit_note_viewmodel.dart';

class CustomerCreditInvoiceListPage extends StatelessWidget {
  const CustomerCreditInvoiceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CreditNoteScope(
            onBindReady: (model) {
              model.getCompanyDetails();
            },
            child: (model) {
              return Expanded(
                child: Column(
                  children: [
                    AppBarPanel(title: model.selectedCompany.data?.name ?? ""),
                    Expanded(
                      child: ViewStatePresenter.noWrap(
                        viewState: model.companyTransactionList,
                        onEmpty: (state) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              EmptyBoxLogo(),
                            ],
                          );
                        },
                        onData: (transactions) {
                          return TransactionPanel(transactions: transactions);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class TransactionPanel extends StatefulWidget {
  final List<CompanyTransaction> transactions;

  const TransactionPanel({super.key, required this.transactions});

  @override
  State<TransactionPanel> createState() => _TransactionPanelState();
}

class _TransactionPanelState extends State<TransactionPanel> {
  final Map<String, List<CompanyTransaction>> transaction = {};

  @override
  void initState() {
    super.initState();

    for (var e in widget.transactions) {
      String dateKey = utils.dateTime.format(format: "dd MMM yyyy", dateTime: e.date) ?? "";
      if (!transaction.containsKey(dateKey)) {
        transaction[dateKey] = [];
      }
      transaction[dateKey]?.add(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: transaction.keys.toList().map((e) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 12.0),
              child: UIText.text(text: e),
            ),
            ListView.separated(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return TransactionItem(transaction: transaction[e]!.elementAt(index));
              },
              separatorBuilder: (context, index) {
                return Container();
              },
              itemCount: transaction[e]?.length ?? 0,
            ),
          ],
        );
      }).toList(),
    );
  }
}

class TransactionItem extends StatelessWidget {
  const TransactionItem({super.key, required this.transaction});

  final CompanyTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return UIButton.transparent(
      padding: EdgeInsets.zero,
      onTap: () {
        if (transaction.type == TransactionType.invoice) {
          utils.navigation.pushNamed(context, name: PageName.customer_credit_invoice_details.name, arguments: transaction.id);
        } else if (transaction.type == TransactionType.payment) {
          utils.navigation.pushNamed(context, name: PageName.customer_credit_payment_details.name, arguments: transaction.id);
        } else if (transaction.type == TransactionType.deliveryOrder) {
          utils.navigation.pushNamed(context, name: PageName.customer_credit_do_details.name, arguments: transaction.id);
        }
      },
      child: Container(
        color: context.color.surface,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
               UIText.text(text: transaction.name),
               if(transaction.type == TransactionType.payment)
               UIText.text(text: "(" + transaction.subname +")", textStyle: TextStyle(fontSize: 10),),
            ]),
            Row(
              children: [
                UIText.text(text: transaction.amount.toString()),
                Icon(Icons.chevron_right),
              ],
            )
          ],
        ),
      ),
    );
  }
}
