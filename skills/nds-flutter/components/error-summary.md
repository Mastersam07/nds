# Error summary

Lists every error after a submit fails, each linking to its field.

NDS spec: `error-summary`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/error-summary/

## Guidance

- Show it at the top of the form, and repeat each message on its field.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `errors` | `List<NdsErrorItem>` | – | Text and an `onTap` that focuses the field, in field order. |
| `title` | `String` | There is a problem | Keep the default. |
| `focusNode` | `FocusNode?` | – | Request focus after submit so screen readers announce it. |

## In a form

Submit with empty fields. Focus moves to the summary; each link focuses its field.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ErrorSummaryFormExample extends StatefulWidget {
  const ErrorSummaryFormExample({super.key});

  @override
  State<ErrorSummaryFormExample> createState() => _ErrorSummaryFormExampleState();
}

class _ErrorSummaryFormExampleState extends State<ErrorSummaryFormExample> {
  final _summaryFocus = FocusNode();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _submitted = false;

  String? get _nameError => _submitted && _name.text.trim().isEmpty ? 'Enter your full name' : null;
  String? get _phoneError => _submitted && _phone.text.length != 10 ? 'Enter a phone number, like 803 123 4567' : null;

  void _submit() {
    setState(() => _submitted = true);
    if (_nameError != null || _phoneError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _summaryFocus.requestFocus());
    } else {
      NdsToast.show(context, status: .success, title: 'Application sent', message: 'Your reference is NDS-2026-0042.');
    }
  }

  @override
  void dispose() {
    for (final n in [_summaryFocus, _nameFocus, _phoneFocus]) {
      n.dispose();
    }
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errors = [
      if (_nameError case final nameError?) NdsErrorItem(text: nameError, onTap: _nameFocus.requestFocus),
      if (_phoneError case final phoneError?) NdsErrorItem(text: phoneError, onTap: _phoneFocus.requestFocus),
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          if (errors.isNotEmpty) ...[
            NdsErrorSummary(errors: errors, focusNode: _summaryFocus),
            const SizedBox(height: NdsSpacing.s300),
          ],
          NdsTextInput(
            label: 'Full name',
            controller: _name,
            focusNode: _nameFocus,
            errorText: _nameError,
            onChanged: (_) {
              if (_submitted) setState(() {});
            },
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsTextInput(
            label: 'Phone number',
            type: .phone,
            controller: _phone,
            focusNode: _phoneFocus,
            errorText: _phoneError,
            onChanged: (_) {
              if (_submitted) setState(() {});
            },
          ),
          const SizedBox(height: NdsSpacing.s300),
          Align(
            alignment: .centerStart,
            child: NdsButton(label: 'Submit application', onPressed: _submit),
          ),
        ],
      ),
    );
  }
}
```
