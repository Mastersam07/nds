# nds_lints

An analyzer plugin with lint rules and quick fixes for code that uses
nds_flutter. It needs Dart 3.10 or later.

## prefer_dot_shorthands

Reports `Type.member` where the context type already names `Type`, so the
dot shorthand `.member` means exactly the same thing:

```dart
Row(mainAxisSize: MainAxisSize.min)       // reported
Row(mainAxisSize: .min)                   // preferred

Padding(padding: const EdgeInsets.all(8)) // reported
Padding(padding: const .all(8))           // preferred
```

The rule checks the resolved code, not the text. The shorthand must reach
the same enum value, static member or constructor, or a member of the context
type that forwards to it: `EdgeInsetsGeometry.all` redirects to
`EdgeInsets.all`, and `AlignmentGeometry.center` holds the same constant as
`Alignment.center`. It never reports a member inside its own declaration,
where the shorthand would refer to itself.

It covers arguments, typed variables and fields, assignments, default
values, declared return types, `==` and `!=`, switch cases and arms, and
typed list literals.

The quick fix removes the type name, at one place or everywhere in a file.

## Enable it

In `analysis_options.yaml`, at the root of the package:

```yaml
plugins:
  nds_lints:
    path: tool/nds_lints
    diagnostics:
      prefer_dot_shorthands: true
```

Restart the analysis server after changing this section.

## Test it

```sh
dart test
```
