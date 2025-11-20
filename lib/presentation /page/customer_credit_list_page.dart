import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/presenter/view_state_presenter.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/keyboard.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:flutter_one/ui/widget/to_review/textfield.dart';
import 'package:ice/domain/model/company.dart';
import 'package:ice/domain/model/company_list.dart';
import 'package:ice/domain/model/credit.dart';
import 'package:ice/domain/model/invoice.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/error_state_widget.dart';
import 'package:ice/viewmodel/credit_note_viewmodel.dart';
import 'package:flutter_one/ui/widget/refresher.dart';

enum CreditFilter { all, extra, credit }

class CustomerCreditListPage extends StatefulWidget {
  const CustomerCreditListPage({super.key});

  @override
  State<CustomerCreditListPage> createState() => _CustomerCreditListPageState();
}

class _CustomerCreditListPageState extends State<CustomerCreditListPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  CreditFilter _filter = CreditFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Company> _filteredCompanies(List<Company> companies) {
    switch (_filter) {
      case CreditFilter.extra:
        return companies.where((c) => c.credit.isNegative).toList();
      case CreditFilter.credit:
        return companies.where((c) => c.credit.amount > 0).toList();
      case CreditFilter.all:
      default:
        return companies;
    }
  }

  @override
  Widget build(BuildContext context) {
    return UIKeyboard(
      child: Scaffold(
        body: Column(
          children: [
            AppBarPanel(title: "Customer List"),
            SearchPanel(
              controller: _searchCtrl,
            ),
            CreditNoteScope(
              onBindReady: (model) {
                model.refreshCompanies();
              },
              child: (model) {
                return ViewStatePresenter.noWrap(
                  viewState: model.companies,
                  onError: (state) {
                    return ErrorStateWidget(state: state);
                  },
                  onData: (company) {
                    return Expanded(
                      child: Column(
                        children: [
                          TotalNotePanel(
                            totalCredit: company.totalCredit,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: DropdownButton<CreditFilter>(
                                isExpanded: true,
                                value: _filter,
                                items: const [
                                  DropdownMenuItem(value: CreditFilter.all, child: Text('All')),
                                  DropdownMenuItem(value: CreditFilter.extra, child: Text('Extra')),
                                  DropdownMenuItem(value: CreditFilter.credit, child: Text('Credit')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _filter = val);
                                },
                              ),
                            ),
                          ),
                          Expanded(
                            child: CompanyListPanel(
                              filterCtrl: _searchCtrl,
                              companies: _filteredCompanies(company.companies),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class TotalNotePanel extends StatelessWidget {
  const TotalNotePanel({super.key, required this.totalCredit});

  final Credit totalCredit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LabelValuePanel(label: "Company", value: "Credit Note (RM)"),
        LabelValuePanel(label: "Total", value: "$totalCredit"),
      ],
    );
  }
}

class CompanyListPanel extends StatefulWidget {
  const CompanyListPanel({super.key, required this.companies, required this.filterCtrl});

  final List<Company> companies;
  final TextEditingController filterCtrl;

  @override
  State<CompanyListPanel> createState() => _CompanyListPanelState();
}

class _CompanyListPanelState extends State<CompanyListPanel> {
  List<Company> filteredList = [];

  @override
  void didUpdateWidget(covariant CompanyListPanel oldWidget) {
    if (widget.companies != oldWidget.companies) {
      onTextChanged();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void initState() {
    super.initState();

    filteredList = widget.companies;
    widget.filterCtrl.addListener(onTextChanged);
  }

  @override
  void dispose() {
    widget.filterCtrl.removeListener(onTextChanged);
    super.dispose();
  }

  void onTextChanged() {
    String text = widget.filterCtrl.text;
    setState(() {
      filteredList = widget.companies.where((e) => e.name.toLowerCase().contains(text.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CreditNoteScope(
      child: (model) {
        return RefreshIndicator(
          onRefresh: () async {
            await model.refreshCompanies();
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemBuilder: (context, index) {
              return CustomerCreditPanel(company: filteredList.elementAt(index));
            },
            separatorBuilder: (context, index) {
              return const SizedBox(height: 16.0);
            },
            itemCount: filteredList.length,
          ),
        );
      },
    );
  }
}

class LabelValuePanel extends StatelessWidget {
  const LabelValuePanel({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          UIText.text(text: label),
          UIText.text(text: value),
        ],
      ),
    );
  }
}

class SearchPanel extends StatelessWidget {
  const SearchPanel({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      child: UITextField.general(
        controller: controller,
        enabledInputBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.transparent)),
        focusedInputBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: context.color.primary)),
        backgroundColor: context.color.surface,
        contentPadding: const EdgeInsets.all(16.0),
        prefixWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Icon(Icons.search),
        ),
        hint: "Search",
        hintTextStyle: context.textStyle.light,
      ),
    );
  }
}

class CustomerCreditPanel extends StatelessWidget {
  const CustomerCreditPanel({super.key, required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    return CreditNoteScope(
      child: (model) {
        return UIButton.transparent(
          padding: EdgeInsets.zero,
          onTap: () async {
            await model.selectCompany(company);
            utils.navigation.pushNamed(context, name: PageName.customer_credit_info.name);
          },
          child: Container(
            decoration: BoxDecoration(
              color: context.color.surface,
              borderRadius: BorderRadius.circular(16.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
            child: Row(
              children: [
                Expanded(child: UIText.text(text: company.name)),
                const SizedBox(width: 16.0),
                CreditPanel(credit: company.credit),
                Icon(
                  Icons.keyboard_arrow_right,
                  color: context.color.primary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CreditPanel extends StatelessWidget {
  const CreditPanel({super.key, required this.credit});

  final Credit credit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: credit.isNegative ? Colors.orange : Colors.red,
        ),
      ),
      child: UIText.text(
        text: credit.toString(),
        textStyle: context.textStyle.bold.copyWith(
          color: credit.isNegative ? Colors.orange : Colors.red,
          fontSize: 12.0,
        ),
      ),
    );
  }
}
