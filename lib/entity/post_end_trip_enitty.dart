import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:ice/api_returned_executor.dart';
import 'package:ice/domain/model/wastage.dart';
import 'package:ice/extension/utility_extension.dart';

class PostEndTripEntity extends ApiEmptyReturnedExecutor<PostEndTripRequest> {
  @override
  String get path => "api/v1/driver/trip/end";

  @override
  Future<Map<String, dynamic>> run(PostEndTripRequest request) async {
    return utils.https.postRequest(
      baseUrl: utils.environment.baseUrl,
      path: path,
      headers: await headers,
      data: {
        "kelindan_id": request.kelindanId,
        "lorry_id": request.lorryId,
        "cash": request.cash.amount,
        "wastage": request.wastage
            .map((e) => {
                  "product_id": e.inventory.id,
                  "quantity": e.quantity.amount,
                })
            .toList(),
      },
    );
  }
}

class PostEndTripRequest {
  final String kelindanId;
  final String lorryId;
  final Decimal cash;
  final List<Wastage> wastage;

  PostEndTripRequest({required this.kelindanId, required this.lorryId, required this.cash, required this.wastage});
}
