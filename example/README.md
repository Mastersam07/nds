# NDS for Flutter docs site

The component browser and docs for `nds_flutter`, built with the package itself.

```sh
flutter create . --platforms web   # first time only
flutter run -d chrome
```

`lib/docs/examples/<component>/<id>.dart` holds the examples; the Code tab shows those exact files. `tool/gen_docs.py` generates `lib/docs/components.dart` (titles, props and guidance for every page).
