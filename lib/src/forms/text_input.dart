import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'editable.dart';
import 'field.dart';

enum NdsTextInputType { text, email, tel, password, number, url, phone }

/// Single-line NDS text field: label, 40px control, hint and error.
///
/// [NdsTextInputType.phone] shows the fixed +234 prefix, which is not part of
/// the value.
///
/// Design guidance: https://www.design.gov.ng/components/text-input/
class NdsTextInput extends StatefulWidget {
  const NdsTextInput({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.type = NdsTextInputType.text,
    this.placeholder,
    this.hint,
    this.errorText,
    this.hasError = false,
    this.enabled = true,
    this.required = false,
    this.optional = false,
    this.prefixText,
    this.suffix,
    this.autofillHints,
    this.inputFormatters,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.width,
    this.onChanged,
    this.onSubmitted,
    this.showLabel = true,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final NdsTextInputType type;
  final String? placeholder;
  final String? hint;

  /// When set, the field is in its error state and shows this message.
  final String? errorText;

  /// Red border without a message of its own, for parts of a group that
  /// shares one error message.
  final bool hasError;
  final bool enabled;
  final bool required;
  final bool optional;

  /// Fixed text before the value, such as "₦". Phone fields set "+234".
  final String? prefixText;
  final Widget? suffix;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final int? maxLength;

  /// Fixed control width for short answers, such as a postcode.
  final double? width;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// The label is still the field's accessible name when hidden.
  final bool showLabel;

  @override
  State<NdsTextInput> createState() => _NdsTextInputState();
}

class _NdsTextInputState extends State<NdsTextInput> with NdsTextFieldOwner<NdsTextInput> {
  @override
  TextEditingController? get externalController => widget.controller;
  @override
  FocusNode? get externalFocusNode => widget.focusNode;
  @override
  String? get initialText => widget.initialValue;

  @override
  void didUpdateWidget(NdsTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    ownerDidUpdate(oldWidget.focusNode);
  }

  TextInputType get _keyboard => switch (widget.type) {
        NdsTextInputType.text => TextInputType.text,
        NdsTextInputType.email => TextInputType.emailAddress,
        NdsTextInputType.tel || NdsTextInputType.phone => TextInputType.phone,
        NdsTextInputType.password => TextInputType.visiblePassword,
        NdsTextInputType.number => TextInputType.number,
        NdsTextInputType.url => TextInputType.url,
      };

  Iterable<String>? get _autofill =>
      widget.autofillHints ??
      switch (widget.type) {
        NdsTextInputType.email => const [AutofillHints.email],
        NdsTextInputType.tel || NdsTextInputType.phone => const [AutofillHints.telephoneNumberNational],
        NdsTextInputType.password => const [AutofillHints.password],
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final isPhone = widget.type == NdsTextInputType.phone;
    final prefix = widget.prefixText ?? (isPhone ? '+234' : null);
    final hasError = widget.hasError || widget.errorText != null;

    final control = NdsHoverRegion(
      builder: (context, hovered) {
        final state = ndsResolveFieldState(
          enabled: widget.enabled,
          hasError: hasError,
          active: hasFocus,
          hovered: hovered,
        );
        return Container(
          height: NdsSpacing.s500,
          width: widget.width,
          decoration: ndsFieldDecoration(theme, state),
          padding: EdgeInsets.symmetric(horizontal: isPhone ? NdsSpacing.s150 : 0),
          child: Row(
            children: [
              if (prefix != null)
                Padding(
                  padding: isPhone
                      ? const EdgeInsets.only(right: NdsSpacing.s100)
                      : const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
                  child: Text(
                    prefix,
                    style: theme.typography.bodyMedium.copyWith(
                      color: widget.enabled ? c.textSecondary : c.textDisabled,
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isPhone ? 0 : NdsSpacing.s150,
                  ).copyWith(left: prefix != null ? 0 : null),
                  child: NdsEditable(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: widget.enabled,
                    placeholder: widget.placeholder,
                    obscureText: widget.type == NdsTextInputType.password,
                    keyboardType: _keyboard,
                    textInputAction: widget.textInputAction,
                    textCapitalization: widget.textCapitalization,
                    autofillHints: _autofill,
                    inputFormatters: [
                      if (widget.type == NdsTextInputType.number || isPhone)
                        FilteringTextInputFormatter.digitsOnly,
                      ...?widget.inputFormatters,
                    ],
                    maxLength: widget.maxLength ?? (isPhone ? 10 : null),
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    semanticLabel: widget.label,
                  ),
                ),
              ),
              if (widget.suffix != null) widget.suffix!,
            ],
          ),
        );
      },
    );

    return NdsFieldLayout(
      label: widget.showLabel ? widget.label : null,
      required: widget.required,
      optional: widget.optional,
      enabled: widget.enabled,
      hint: widget.hint,
      error: widget.errorText,
      control: widget.width == null ? control : Align(alignment: AlignmentDirectional.centerStart, child: control),
    );
  }
}

/// Multi-line NDS field. Starts at [rows] lines, grows to 12, then scrolls.
///
/// With [maxLength] set, the hint becomes a live character countdown.
///
/// Design guidance: https://www.design.gov.ng/components/textarea/
class NdsTextarea extends StatefulWidget {
  const NdsTextarea({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.placeholder,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.optional = false,
    this.rows = 5,
    this.maxLength,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? placeholder;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;
  final bool optional;
  final int rows;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  State<NdsTextarea> createState() => _NdsTextareaState();
}

class _NdsTextareaState extends State<NdsTextarea> with NdsTextFieldOwner<NdsTextarea> {
  @override
  TextEditingController? get externalController => widget.controller;
  @override
  FocusNode? get externalFocusNode => widget.focusNode;
  @override
  String? get initialText => widget.initialValue;

  @override
  void didUpdateWidget(NdsTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);
    ownerDidUpdate(oldWidget.focusNode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final hasError = widget.errorText != null;
    final maxLength = widget.maxLength;

    final control = NdsHoverRegion(
      builder: (context, hovered) {
        final state = ndsResolveFieldState(
          enabled: widget.enabled,
          hasError: hasError,
          active: hasFocus,
          hovered: hovered,
        );
        return Container(
          decoration: ndsFieldDecoration(theme, state),
          padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s100),
          child: NdsEditable(
            controller: controller,
            focusNode: focusNode,
            enabled: widget.enabled,
            placeholder: widget.placeholder,
            maxLines: 12,
            minLines: widget.rows,
            maxLength: maxLength,
            textCapitalization: TextCapitalization.sentences,
            onChanged: widget.onChanged,
            semanticLabel: widget.label,
          ),
        );
      },
    );

    String? hint = widget.hint;
    if (maxLength != null) {
      return ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final left = maxLength - value.text.characters.length;
          final count = left == 1 ? 'You have 1 character remaining' : 'You have $left characters remaining';
          return NdsFieldLayout(
            label: widget.label,
            required: widget.required,
            optional: widget.optional,
            enabled: widget.enabled,
            hint: hint == null ? count : '$hint $count',
            error: widget.errorText,
            control: control,
          );
        },
      );
    }
    return NdsFieldLayout(
      label: widget.label,
      required: widget.required,
      optional: widget.optional,
      enabled: widget.enabled,
      hint: hint,
      error: widget.errorText,
      control: control,
    );
  }
}
