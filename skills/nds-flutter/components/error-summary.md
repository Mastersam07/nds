# Error summary

Lists every error after a submit fails, each linking to its field.

NDS spec: `error-summary`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/error-summary/

## Guidance

- Show it when a submit fails, listing every error as a link to its field, in field order.
- Show it at the top of the form. NDS pages differ: the error summary page puts it just above the submit button.
- Repeat each message on its field, in the same words.
- Start the page title with "Error: " while there are errors, like "Error: Contact us".
- Move focus to the summary after a failed submit, so screen readers announce it first.
- Keep the title "There is a problem". Avoid "Oops", "Sorry", "Please" and "Invalid".
- Don't use it for success messages, and don't check fields while people type.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `errors` | `List<NdsErrorItem>` | – | Text and an `onTap` that focuses the field, in field order. |
| `title` | `String` | There is a problem | Keep the default. |
| `focusNode` | `FocusNode?` | – | Request focus after submit so screen readers announce it. |

## In a form

Submit with empty fields. Focus moves to the summary; each link focuses its field. A valid submit shows the reference in an alert.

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
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  bool _submitted = false;
  bool _sent = false;

  String? get _emailError =>
      _submitted && !_email.text.contains('@') ? 'Enter an email address, like name@example.com' : null;
  String? get _phoneError => _submitted && _phone.text.length != 10 ? 'Enter a phone number, like 803 123 4567' : null;

  void _submit() {
    setState(() {
      _submitted = true;
      _sent = _emailError == null && _phoneError == null;
    });
    if (!_sent) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _summaryFocus.requestFocus());
    }
  }

  @override
  void dispose() {
    for (final n in [_summaryFocus, _emailFocus, _phoneFocus]) {
      n.dispose();
    }
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errors = [
      if (_emailError case final emailError?) NdsErrorItem(text: emailError, onTap: _emailFocus.requestFocus),
      if (_phoneError case final phoneError?) NdsErrorItem(text: phoneError, onTap: _phoneFocus.requestFocus),
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          if (_sent) ...[
            const NdsAlert(
              status: .success,
              title: 'Application sent',
              message: 'Keep your reference number to track your application.',
              reference: 'NDS-2026-0042',
            ),
            const SizedBox(height: NdsSpacing.s300),
          ],
          if (errors.isNotEmpty) ...[
            NdsErrorSummary(errors: errors, focusNode: _summaryFocus),
            const SizedBox(height: NdsSpacing.s300),
          ],
          NdsTextInput(
            label: 'Email address',
            type: .email,
            controller: _email,
            focusNode: _emailFocus,
            errorText: _emailError,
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
