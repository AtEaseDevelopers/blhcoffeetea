import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_one/model/decimal.dart';
import 'package:flutter_one/ui/widget/button.dart';
import 'package:flutter_one/ui/widget/text.dart';
import 'package:flutter_one/extension/theme_extension.dart';
import 'package:flutter_one/dependency/utility_manager.dart';
import 'package:flutter_one/ui/widget/image_view.dart';
import 'package:intl/intl';

class UITextField extends StatelessWidget {
  const UITextField._({
    Key? key,
    required this.setup,
    this.isPassword = false,
    this.isSelection = false,
    this.isCurrency = false,
  }) : super(key: key);

  final Setup setup;

  final bool isPassword, isSelection, isCurrency;

  factory UITextField.general({
    required TextEditingController controller,
    int? maxLines,
    bool isEnable = true,
    bool isInteractive = true,
    bool isAutoCorrect = false,
    String? hint,
    Widget? prefixWidget,
    Widget? suffixWidget,
    TextInputType? inputType,
    TextInputAction? inputAction,
    TextStyle? hintTextStyle,
    TextStyle? inputTextStyle,
    EdgeInsets contentPadding = const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 0.0),
    Function(String)? onChanged,
    Function(String)? onSubmit,
    InputBorder? disabledInputBorder,
    InputBorder? enabledInputBorder,
    InputBorder? focusedInputBorder,
    Color? backgroundColor,
    TextCapitalization? textCapitalization,
    List<TextInputFormatter>? formatters,
    FocusNode? node,
  }) {
    return UITextField._(
      setup: Setup._(
        controller: controller,
        isObscure: false,
        isEnable: isEnable,
        isInteractive: isInteractive,
        isAutoCorrect: isAutoCorrect,
        maxLines: maxLines,
        hint: hint,
        prefixWidget: prefixWidget,
        suffixWidget: suffixWidget,
        inputType: inputType,
        inputAction: inputAction,
        hintTextStyle: hintTextStyle,
        inputTextStyle: inputTextStyle,
        contentPadding: contentPadding,
        disabledInputBorder: disabledInputBorder,
        enabledInputBorder: enabledInputBorder,
        focusedInputBorder: focusedInputBorder,
        onChanged: onChanged,
        onSubmit: onSubmit,
        backgroundColor: backgroundColor,
        textCapitalization: textCapitalization,
        formatters: formatters,
        node: node,
      ),
    );
  }

  factory UITextField.password({
    required TextEditingController controller,
    bool isEnable = true,
    bool isInteractive = true,
    String? hint,
    Widget? prefixWidget,
    Widget? suffixWidget,
    TextInputType? inputType,
    TextInputAction? inputAction,
    TextStyle? hintTextStyle,
    TextStyle? inputTextStyle,
    EdgeInsets contentPadding = const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 0.0),
    Function(String)? onChanged,
    Function(String)? onSubmit,
    InputBorder? disabledInputBorder,
    InputBorder? enabledInputBorder,
    InputBorder? focusedInputBorder,
    Color? backgroundColor,
    List<TextInputFormatter>? formatters,
    FocusNode? node,
  }) {
    return UITextField._(
      isPassword: true,
      setup: Setup._(
        controller: controller,
        isObscure: true,
        isEnable: isEnable,
        isInteractive: isInteractive,
        maxLines: 1,
        hint: hint,
        prefixWidget: prefixWidget,
        suffixWidget: suffixWidget,
        inputType: inputType,
        inputAction: inputAction,
        hintTextStyle: hintTextStyle,
        inputTextStyle: inputTextStyle,
        contentPadding: contentPadding,
        disabledInputBorder: disabledInputBorder,
        enabledInputBorder: enabledInputBorder,
        focusedInputBorder: focusedInputBorder,
        onChanged: onChanged,
        onSubmit: onSubmit,
        backgroundColor: backgroundColor,
        formatters: formatters,
        node: node,
      ),
    );
  }

  factory UITextField.selection({
    required TextEditingController controller,
    int? maxLines,
    String? hint,
    Widget? prefixWidget,
    TextStyle? hintTextStyle,
    TextStyle? inputTextStyle,
    EdgeInsets contentPadding = const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 0.0),
    Function(String)? onChanged,
    Function(String)? onSubmit,
    Function? onSelection,
    InputBorder? disabledInputBorder,
    InputBorder? enabledInputBorder,
    InputBorder? focusedInputBorder,
    Color? backgroundColor,
    FocusNode? node,
  }) {
    return UITextField._(
      isSelection: true,
      setup: Setup._(
        controller: controller,
        hint: hint,
        hintTextStyle: hintTextStyle,
        inputTextStyle: inputTextStyle,
        maxLines: 1,
        prefixWidget: prefixWidget,
        isObscure: false,
        isEnable: false,
        isInteractive: false,
        contentPadding: contentPadding,
        suffixWidget: const Icon(
          Icons.arrow_drop_down,
          color: Colors.black,
        ),
        disabledInputBorder: disabledInputBorder,
        enabledBorder: enabledInputBorder,
        focusedInputBorder: focusedInputBorder,
        onChanged: onChanged,
        onSubmit: onSubmit,
        onSelection: onSelection,
        backgroundColor: backgroundColor,
        node: node,
      ),
    );
  }

  factory UITextField.currency({
    required CurrencyTextEditingController currencyController,
    int? maxLines,
    String? hint,
    Widget? prefixWidget,
    TextStyle? hintTextStyle,
    TextStyle? inputTextStyle,
    EdgeInsets contentPadding = const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 0.0),
    Function(String)? onChanged,
    Function(String)? onSubmit,
    Function? onSelection,
    InputBorder? disabledInputBorder,
    InputBorder? enabledInputBorder,
    InputBorder? focusedInputBorder,
    Color? backgroundColor,
    FocusNode? node,
  }) {
    return UITextField._(
      isCurrency: true,
      setup: Setup._(
          controller: currencyController.controller,
          currencyController: currencyController,
          hint: hint,
          hintTextStyle: hintTextStyle,
          inputTextStyle: inputTextStyle,
          maxLines: 1,
          prefixWidget: prefixWidget,
          isObscure: false,
          isEnable: false,
          isInteractive: false,
          contentPadding: contentPadding,
          disabledInputBorder: disabledInputBorder,
          enabledBorder: enabledInputBorder,
          focusedInputBorder: focusedInputBorder,
          onChanged: onChanged,
          onSubmit: onSubmit,
          onSelection: onSelection,
          backgroundColor: backgroundColor,
          node: node),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isPassword) {
      return _UIPasswordField(
        setup: setup,
      );
    }

    if (isSelection) {
      return _UISelectionField(
        setup: setup,
      );
    }

    if (isCurrency) {
      return _UICurrencyTextField(
        setup: setup,
      );
    }

    return _UIGeneralTextField(
      setup: setup,
    );
  }
}

class _UISelectionField extends StatelessWidget {
  const _UISelectionField({
    Key? key,
    required this.setup,
  }) : super(key: key);

  final Setup setup;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () {
        utils.screen.dismissKeyboard(context);
        setup.onSelection?.call();
      },
      child: _UIGeneralTextField(
        setup: setup,
      ),
    );
  }
}

class _UIGeneralTextField extends StatelessWidget {
  const _UIGeneralTextField({
    required this.setup,
  });

  final Setup setup;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onTapOutside: (event) {
        utils.screen.detachPrimaryFocus();
      },
      focusNode: setup.node,
      enabled: setup.isEnable,
      enableInteractiveSelection: setup.isInteractive,
      textInputAction: setup.inputAction,
      controller: setup.controller,
      maxLines: setup.maxLines,
      cursorColor: Theme.of(context).textSelectionTheme.cursorColor,
      obscureText: setup.isObscure,
      autocorrect: setup.isAutoCorrect,
      style: setup.inputTextStyle,
      keyboardType: setup.inputType,
      onChanged: setup.onChanged,
      onSubmitted: setup.onSubmit,
      decoration: InputDecoration(
        filled: setup.backgroundColor != null,
        fillColor: setup.backgroundColor,
        suffixIcon: setup.suffixWidget,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 0,
          minHeight: 0,
        ),
        prefixIcon: setup.prefixWidget,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 0,
          minHeight: 0,
        ),
        hintText: setup.hint,
        hintStyle: setup.hintTextStyle,
        isDense: true,
        contentPadding: setup.contentPadding,
        disabledBorder: setup.disabledInputBorder,
        enabledBorder: setup.enabledInputBorder,
        focusedBorder: setup.focusedInputBorder,
      ),
      textCapitalization: setup.textCapitalization ?? TextCapitalization.none,
      inputFormatters: setup.formatters,
    );
  }
}

class _UIPasswordField extends StatefulWidget {
  const _UIPasswordField({
    Key? key,
    required this.setup,
  }) : super(key: key);

  final Setup setup;

  @override
  State<_UIPasswordField> createState() => _UIPasswordFieldState();
}

class _UIPasswordFieldState extends State<_UIPasswordField> {
  bool isReveal = false;

  @override
  Widget build(BuildContext context) {
    return _UIGeneralTextField(
      setup: widget.setup.copyWith(
        isObscure: !isReveal,
        suffixWidget: GestureDetector(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
            ),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                isReveal ? Theme.of(context).colorScheme.secondary : Colors.grey,
                BlendMode.srcIn,
              ),
              child: UIImageView.asset(
                assetPath: isReveal ? context.image.iconShowPassword : context.image.iconHidePassword,
                height: 20.0,
                width: 20.0,
                scaleType: BoxFit.cover,
              ),
            ),
          ),
          onTap: () {
            setState(() {
              isReveal = !isReveal;
            });
          },
        ),
      ),
    );
  }
}

class _UICurrencyTextField extends StatefulWidget {
  const _UICurrencyTextField({
    required this.setup,
  });

  final Setup setup;

  @override
  State<_UICurrencyTextField> createState() => _UICurrencyTextFieldState();
}

class _UICurrencyTextFieldState extends State<_UICurrencyTextField> {
  bool _isFocus = false;

  late FocusNode _focus;

  @override
  void initState() {
    super.initState();

    print("_UICurrencyTextFieldState initState: ${widget.setup.currencyController.hashCode}");

    if (widget.setup.node == null) {
      _focus = FocusNode();
    } else {
      _focus = widget.setup.node!;
    }

    _focus.addListener(_onFocusChanged);

    // Add listener to the CurrencyTextEditingController
    widget.setup.currencyController?.addListener(_onCurrencyChanged);
  }

  @override
  void didUpdateWidget(covariant _UICurrencyTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    print("_UICurrencyTextFieldState didUpdateWidget: ${widget.setup.currencyController.hashCode}");
    // Remove listener from the old controller if it was different
    if (widget.setup.currencyController != oldWidget.setup.currencyController) {
      oldWidget.setup.currencyController?.removeListener(_onCurrencyChanged);
      // Add listener to the new controller
      widget.setup.currencyController?.addListener(_onCurrencyChanged);
    }
    if (widget.setup.node != oldWidget.setup.node) {
       _focus.removeListener(_onFocusChanged);
       if (widget.setup.node == null) {
         _focus = FocusNode();
       } else {
         _focus = widget.setup.node!;
       }
       _focus.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    print("_UICurrencyTextFieldState dispose: ${widget.setup.currencyController.hashCode}");
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    // Remove listener from the CurrencyTextEditingController
    widget.setup.currencyController?.removeListener(_onCurrencyChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _isFocus = _focus.hasFocus == true;
    });
  }

  // Listener for currency changes
  void _onCurrencyChanged() {
    print("_onCurrencyChanged triggered");
    setState(() {
      print("setState called in _onCurrencyChanged");
      // Rebuild to update the displayed text
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextField(
          onTapOutside: (event) {
            utils.screen.detachPrimaryFocus();
          },
          focusNode: _focus,
          controller: widget.setup.controller,
          cursorWidth: 0.0,
          style: context.textStyle.medium.copyWith(color: Colors.transparent),
          selectionControls: null,
          enableSuggestions: false,
          keyboardType: TextInputType.number,
          enableInteractiveSelection: false,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (text) {
            setState(() {});
          },
          decoration: InputDecoration(
            filled: widget.setup.backgroundColor != null,
            fillColor: widget.setup.backgroundColor,
            suffixIcon: widget.setup.suffixWidget,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            prefixIcon: widget.setup.prefixWidget,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            hintText: widget.setup.hint,
            hintStyle: widget.setup.hintTextStyle,
            isDense: true,
            contentPadding: widget.setup.contentPadding,
            disabledBorder: widget.setup.disabledInputBorder,
            enabledBorder: widget.setup.enabledInputBorder,
            focusedBorder: widget.focusedInputBorder,
          ),
        ),
        Padding(
          padding: widget.setup.contentPadding ?? EdgeInsets.zero,
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (!_isFocus) _focus.requestFocus();
                },
                child: UIText.text(
                  text: widget.setup.currencyController?.display ?? "",
                  textStyle: widget.setup.inputTextStyle,
                ),
              ),
              if (_isFocus) const BlinkingCursor(),
            ],
          ),
        ),
      ],
    );
  }
}

class BlinkingCursor extends StatefulWidget {
  final double height;
  final double width;
  final Duration blinkDuration;

  const BlinkingCursor({
    super.key,
    this.height = 24,
    this.width = 2,
    this.blinkDuration = const Duration(milliseconds: 200),
  });

  @override
  State<BlinkingCursor> createState() => _BlinkingCursorState();
}

class CurrencyTextEditingController extends ChangeNotifier {
  final TextEditingController controller = TextEditingController();
  late Decimal _decimal;

  CurrencyTextEditingController(Decimal currency) {
    _decimal = currency;
    _update();
    notifyListeners(); // Notify listeners after initial setup
  }

  Decimal get decimal => Decimal.fromText(controller.text, decimal: _decimal.kDecimal);

  double get amount => decimal.amount;

  String get display => decimal.display;

  set currency(Decimal currency) {
    _decimal = currency;
    _update();
    notifyListeners(); // Notify listeners when currency is set
  }

  void _update() {
    controller.text = _decimal.text;
    // No notifyListeners() here, as changes via controller.text will be handled by the listener in _UICurrencyTextFieldState
  }

  // Add this method to allow updating the decimal value programmatically
  void setDecimal(Decimal currency) {
    _decimal = currency;
    _update();
    notifyListeners(); // Notify listeners after programmatic update
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class Setup {
  Setup._({
    required this.controller,
    this.currencyController,
    this.isObscure = false,
    this.isEnable = true,
    this.isInteractive = true,
    this.isAutoCorrect = false,
    this.backgroundColor,
    this.contentPadding,
    this.maxLines,
    this.hint,
    this.prefixWidget,
    this.suffixWidget,
    this.inputType,
    this.inputAction,
    this.hintTextStyle,
    this.inputTextStyle,
    this.disabledInputBorder,
    this.enabledInputBorder,
    this.focusedInputBorder,
    this.onChanged,
    this.onSubmit,
    Function? onSelection,
    this.textCapitalization,
    this.formatters,
    this.node,
  });

  String? hint;
  int? maxLines;
  TextInputType? inputType;
  EdgeInsets? contentPadding;
  TextInputAction? inputAction;
  Widget? prefixWidget, suffixWidget;
  bool isObscure, isEnable, isInteractive, isAutoCorrect;
  TextStyle? hintTextStyle, inputTextStyle;
  InputBorder? disabledInputBorder, enabledInputBorder, focusedInputBorder;
  Function(String)? onChanged, onSubmit;
  Function? onSelection;
  TextEditingController controller;
  CurrencyTextEditingController? currencyController;
  Color? backgroundColor;
  TextCapitalization? textCapitalization;
  List<TextInputFormatter>? formatters;
  FocusNode? node;

  Setup copyWith({
    Widget? suffixWidget,
    bool? isObscure,
  }) {
    return this
      ..suffixWidget = suffixWidget
      ..isObscure = isObscure ?? this.isObscure;
  }
} 