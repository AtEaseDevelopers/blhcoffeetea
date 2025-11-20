import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:ice/api_returned_executor.dart';
import 'package:ice/domain/model/inventory.dart';
import 'package:ice/extension/utility_extension.dart';

class PostRequestTransferStockEntity extends ApiEmptyReturnedExecutor<PostRequestTransferStockRequest> {
  @override
  String get path => "api/v1/driver/stock/transfer";

  @override
  Future<Map<String, dynamic>> run(PostRequestTransferStockRequest request) async {
    return utils.https.postRequest(
      baseUrl: utils.environment.baseUrl,
      headers: await headers,
      path: path,
      data: {
        "driver_id": request.driverId,
        "transferdetail": request.productQty.keys
            .map(
              (e) => {
                "product_id": e.id,
                "quantity": request.productQty[e],
              },
            )
            .toList()
      },
    );
  }
}

class PostRequestTransferStockRequest {
  final String driverId;
  final Map<Inventory, int> productQty;

  PostRequestTransferStockRequest({required this.driverId, required this.productQty});
}
