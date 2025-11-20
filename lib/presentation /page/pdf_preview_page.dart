import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_one/dependency/service_manager.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/pdf_view.dart';
import 'package:ice/extension/service_extension.dart';
import 'package:ice/presentation%20/widget/appbar_panel.dart';

class PdfData {
  final String title;
  final File pdfFile;

  PdfData({required this.title, required this.pdfFile});
}

class PdfPreviewPage extends StatelessWidget {
  const PdfPreviewPage({super.key, required this.pdfData});

  final PdfData pdfData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBarPanel(
            title: pdfData.title,
            action: UIButton.transparent(
              onTap: () {
                utils.share.file(pdfData.pdfFile, "");
              },
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Icon(
                Icons.print,
                color: context.color.primary,
              ),
            ),
          ),
          Expanded(
            child: UIPdfView.file(
              filePath: pdfData.pdfFile.path,
            ),
          ),
        ],
      ),
    );
  }
}

class PdfFileViewModel extends ViewModel {
  Future<File?> getCustomerDeliveryOrderFile(String orderId) async {
    try {
      isBusy(true);
      File doFile = await services.company.getDeliveryOrderFileById(orderId);
      isBusy(false);

      return doFile;
    } catch (error) {
      isBusy(false);
      utils.httpError.handleError(error);
    }

    return null;
  }

  Future<File?> getCustomerPaymentFile(String paymentId) async {
    try {
      isBusy(true);
      File paymentFile = await services.company.getPaymentFileById(paymentId);
      isBusy(false);

      return paymentFile;
    } catch (error) {
      isBusy(false);
      utils.httpError.handleError(error);
    }

    return null;
  }

  Future<File?> getCustomerInvoiceFile(String invoiceId) async {
    try {

      isBusy(true);
      File invoiceFile = await services.company.getInvoiceFileById(invoiceId);
      isBusy(false);

      return invoiceFile;
    } catch (error) {
      isBusy(false);
      utils.httpError.handleError(error);
    }

    return null;
  }
}
