import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/route_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/dialog/button_dialog.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:ice/domain/enum/app_type.dart';
import 'package:ice/domain/enum/payment_method.dart';
import 'package:ice/domain/model/payment_result.dart';
import 'package:ice/domain/model/result.dart';
import 'package:ice/extension/utility_extension.dart';
import 'package:ice/ice_app.dart';
import 'package:ice/presentation%20/page/pdf_preview_page.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/presentation%20/widget/success_logo.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.result});

  final Result<PaymentResult> result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBarPanel(hasBack: false, title: "Order Acknowledgement"),
          Expanded(
            child: Column(
              children: [
                SuccessLogo(),
                const SizedBox(height: 24.0),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: UIText.text(
                    text: result.message,
                    textAlign: TextAlign.center,
                  ),
                ),
                const Spacer(),
                ActionButton(
                  result: result.data,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({super.key, required this.result});

  final PaymentResult? result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      color: context.color.surface,
      child: Row(
        children: [
          Expanded(
            child: UIButton.border(
              padding: const EdgeInsets.all(16.0),
              onTap: () {
                router.goNamed(name: PageName.dashboard.name);
              },
              radius: BorderRadius.circular(50.0),
              child: UIText.text(
                text: "Close",
                textStyle: context.textStyle.regular.copyWith(color: context.color.primary),
              ),
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: UIProvider<PdfFileViewModel>(
              viewModel: PdfFileViewModel(),
              child: (model) {
                if (utils.environment.isOneOfTheApp([AppType.abice])) {
                  return CustomButton(
                    name: result?.method == PaymentMethod.credit ? "Delivery Order" : "Receipt",
                    onTap: () async {
                      if (result?.method == PaymentMethod.credit) {
                        File? file = await model.getCustomerDeliveryOrderFile(result?.receiptNo ?? "");
                        if (file != null) {
                          router.pushNamed(name: PageName.pdf_viewer.name, arguments: PdfData(title: "Delivery Order", pdfFile: file));
                        }
                      } else {
                        File? file = await model.getCustomerInvoiceFile(result?.receiptNo ?? "");
                        if (file != null) {
                          router.pushNamed(name: PageName.pdf_viewer.name, arguments: PdfData(title: "Receipt", pdfFile: file));
                        }
                      }
                    },
                  );
                }

                return CustomButton(
                  name: "Receipt",
                  onTap: () async {
                    File? file = await model.getCustomerInvoiceFile(result?.receiptNo ?? "");
                    if (file != null) {
                      router.pushNamed(name: PageName.pdf_viewer.name, arguments: PdfData(title: "Receipt", pdfFile: file));
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
