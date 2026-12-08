# Forms

NDS forms follow the GOV.UK pattern: label, control, hint, then error; one error summary at the top after a failed submit.

```dart
final _summary = FocusNode();
final _nameFocus = FocusNode();
final _name = TextEditingController();
bool _submitted = false;

String? get _nameError => _submitted && _name.text.trim().isEmpty ? 'Enter your full name' : null;

void _submit() {
  setState(() => _submitted = true);
  if (_nameError != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _summary.requestFocus());
  }
}

Column(children: [
  if (_nameError case final error?)
    NdsErrorSummary(focusNode: _summary, errors: [NdsErrorItem(text: error, onTap: _nameFocus.requestFocus)]),
  NdsTextInput(label: 'Full name', controller: _name, focusNode: _nameFocus, errorText: _nameError),
  NdsButton(label: 'Submit application', onPressed: _submit),
])
```

- Validate on submit, not on every keystroke. After the first submit, re-validate as people correct fields.
- Error messages say what to do and repeat in the summary in field order.
- Choose the control by the answer: radios for up to about 6 options, `NdsSelect` beyond, `NdsComboBox` for long lists people know (LGAs, countries), `NdsCheckboxGroup` for several answers, `NdsToggle` only for settings that apply at once.
- Phone numbers: `NdsTextInput(type: .phone)` shows +234 and keeps 10 digits.
- Dates people know (date of birth): `NdsDateInput`; read `parts.date`, which is null until the date is real.
- Names: `NdsInputGroup` with one `NdsTextInput` per part, stacked.
- Mark required with `required: true` or optional with `optional: true`, whichever is fewer.
