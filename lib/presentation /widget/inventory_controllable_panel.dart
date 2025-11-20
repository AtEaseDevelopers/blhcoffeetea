import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:flutter_one/state/viewmodel.dart';
import 'package:flutter_one/state/widget/consumer.dart';
import 'package:flutter_one/state/widget/provider.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/grid_layout.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:flutter_one/ui/widget/to_review/textfield.dart';
import 'package:flutter_one/ui/widget/view_ready.dart';
import 'package:flutter_one/ui/widget/view_resume.dart';
import 'package:ice/domain/model/inventory.dart';
import 'package:ice/presentation%20/widget/custom_button.dart';
import 'package:ice/presentation%20/widget/ice_cube_icon.dart';

class InventoryControllablePanel extends StatelessWidget {
  const InventoryControllablePanel({
    super.key,
    required this.controller,
    required this.showPrice,
    required this.isControllable,
  });

  final bool showPrice;
  final bool isControllable;
  final InventoryController controller;

  @override
  Widget build(BuildContext context) {
    return UIProvider<InventoryController>(
      viewModel: controller,
      child: (model) {
        return UIConsumer<InventoryController>(
          builder: (context, model) {
            return ListView(
              padding: EdgeInsets.all(16.0),
              children: [
                UIGridLayout(
                  column: 2,
                  spacing: 16.0,
                  runSpacing: 16.0,
                  children: model.inventories
                      .map(
                        (e) => GestureDetector(
                          onTap: isControllable
                              ? () {
                                  utils.dialog.showDialogWithChild(
                                    canDismiss: false,
                                    child: ProductItemDialog(
                                      inventory: e,
                                      selectedQty: model.selectedQtyByInventory(e),
                                      onAddInventory: (inventory, quantity) {
                                        model.addInventories(inventory, quantity);
                                      },
                                    ),
                                  );
                                }
                              : null,
                          child: InventoryItem(
                            inventory: e,
                            showPrice: showPrice,
                            balance: model.balanceByInventory(e),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class InventoryItem extends StatelessWidget {
  final Inventory inventory;
  final int balance;
  final bool showPrice;

  const InventoryItem({super.key, required this.inventory, required this.balance, required this.showPrice});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.color.surface,
        borderRadius: BorderRadius.circular(16.0),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          inventory.type.logo,
          const SizedBox(height: 8.0),
          UIText.text(
            text: inventory.name,
            textStyle: context.textStyle.bold,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6.0),
          if (showPrice)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UIText.text(
                  text: "RM ${inventory.price}",
                  textStyle: context.textStyle.light,
                ),
                const SizedBox(height: 6.0),
              ],
            ),
          UIText.text(
            text: "$balance unit",
            textStyle: context.textStyle.light,
          ),
        ],
      ),
    );
  }
}

class ProductItemDialog extends StatefulWidget {
  const ProductItemDialog({super.key, required this.inventory, required this.onAddInventory, required this.selectedQty});

  final Inventory inventory;
  final int selectedQty;
  final Function(Inventory, int) onAddInventory;

  @override
  State<ProductItemDialog> createState() => _ProductItemDialogState();
}

class _ProductItemDialogState extends State<ProductItemDialog> {
  // final CurrencyTextEditingController quantityCtrl = CurrencyTextEditingController(Decimal.value(0, decimal: 0));

  Decimal balance = Decimal.value(0);

  final TextEditingController controller = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    controller.text = widget.selectedQty.toString();
    balance = Decimal.value(widget.inventory.unit.amount.toInt() - widget.selectedQty, decimal: 0);
  }

  void addItem() {
    int quantity = int.parse(controller.text);
    quantity = quantity + 1;
    if (quantity > widget.inventory.unit.amount) return;
    controller.text = quantity.toString();
    balance = Decimal.value(widget.inventory.unit.amount - quantity, decimal: 0);
    setState(() {});
  }

  void minusItem() {
    int quantity = int.parse(controller.text);
    quantity = quantity - 1;
    if (quantity < 0) return;
    controller.text = quantity.toString();
    balance = Decimal.value(widget.inventory.unit.amount - quantity, decimal: 0);
    setState(() {});
  }

  void onAddBasket() {
    int quantitySelected = int.parse(controller.text);
    double quantityExists = widget.inventory.unit.amount;
    if (quantitySelected > quantityExists) {
      utils.toast.short(message: "Exceeds quantity limit");
      return;
    }
    widget.onAddInventory(widget.inventory, quantitySelected.toInt());
    utils.navigation.back(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: context.color.surface,
          borderRadius: BorderRadius.all(Radius.circular(12.0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UIText.text(
              text: widget.inventory.name,
              textStyle: context.textStyle.bold.copyWith(fontSize: 20.0),
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UIButton.solid(
                  colorPrimary: context.color.primary.withAlpha(150),
                  onTap: () {
                    minusItem();
                  },
                  padding: const EdgeInsets.all(8.0),
                  radius: BorderRadius.circular(50.0),
                  child: Icon(
                    Icons.exposure_minus_1,
                    color: context.color.onPrimary,
                  ),
                ),
                const SizedBox(width: 16.0),
                SizedBox(
                  width: 86.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(50),
                    ),
                    child: UITextField.general(
                      controller: controller,
                      enabledInputBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.transparent), borderRadius: BorderRadius.circular(5.0)),
                      focusedInputBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.transparent), borderRadius: BorderRadius.circular(5.0)),
                      backgroundColor: Colors.grey.withAlpha(50),
                      contentPadding: const EdgeInsets.all(16.0),
                      maxLines: 1,
                      inputType: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                    ),

                    // child: UITextField.currency(
                    //   currencyController: quantityCtrl,
                    //   enabledInputBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.transparent), borderRadius: BorderRadius.circular(5.0)),
                    //   focusedInputBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.transparent), borderRadius: BorderRadius.circular(5.0)),
                    //   backgroundColor: Colors.grey.withAlpha(50),
                    //   contentPadding: const EdgeInsets.all(16.0),
                    //   maxLines: 1,
                    // ),
                  ),
                ),
                const SizedBox(width: 16.0),
                UIButton.solid(
                  onTap: () {
                    addItem();
                  },
                  padding: const EdgeInsets.all(8.0),
                  radius: BorderRadius.circular(50.0),
                  child: Icon(
                    Icons.plus_one,
                    color: context.color.onPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            UIText.text(
              text: "Remaining $balance",
              textStyle: context.textStyle.light,
            ),
            const SizedBox(
              height: 32.0,
            ),
            CustomButton(
              name: "Add to Basket",
              onTap: () {
                onAddBasket();
              },
            ),
            const SizedBox(height: 16.0),
            UIButton.border(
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
          ],
        ),
      ),
    );
  }
}

class InventoryController extends ViewModel {
  final Map<Inventory, int> selectedInventories = {};
  List<Inventory> inventories = [];

  void updateInventories(List<Inventory> inventories) {
    this.inventories = inventories;
    notifyListeners();
  }

  int get totalItems {
    int qty = 0;
    for (var e in selectedInventories.values) {
      qty += e;
    }
    return qty;
  }

  Decimal get totalPrice {
    double amount = 0;
    selectedInventories.forEach((inventory, quantity) {
      amount += inventory.price.amount * quantity;
    });
    return Decimal.value(amount);
  }

  int selectedQtyByInventory(Inventory inventory) {
    return selectedInventories[inventory] ?? 0;
  }

  Decimal totalPriceByInventory(Inventory inventory) {
    int qty = selectedQtyByInventory(inventory);
    return Decimal.value(qty * inventory.price.amount);
  }

  int balanceByInventory(Inventory inventory) {
    Inventory? item = inventories.where((e) => e.id == inventory.id).firstOrNull;

    if (item == null) return 0;

    int selectedQty = selectedInventories[inventory] ?? 0;

    return item.unit.amount.toInt() - selectedQty;
  }

  Future<void> addInventories(Inventory inventory, int quantity) async {
    if (selectedInventories.containsKey(inventory) == false) {
      selectedInventories.addAll({inventory: quantity});
    } else {
      selectedInventories[inventory] = quantity;
    }

    if (quantity == 0) {
      selectedInventories.remove(inventory);
    }

    // selectedInventories.addAll(inventories);
    notifyListeners();
  }

  void clearBasket() {
    selectedInventories.clear();
    notifyListeners();
  }
}
