# File upload

Lets people attach a file from their device.

NDS spec: `file-upload`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/file-upload/

## Guidance

- Use it when a service needs a document as evidence, like an ID or proof of address. Ask for one document per question.
- Say the file types and size limit in the hint: "PDF, JPG or PNG. Maximum 5MB."
- Don't use it for information people can type, like a reference number.
- Errors say what to do and name the allowed types: "The selected file must be a PDF, JPG or PNG".
- When a file is rejected, keep its name visible and say why.
- Name the file in remove labels, like "Remove national-id-card.pdf".

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Says what to upload. |
| `files` | `List<NdsUploadedFile>` | – | Name and details of chosen files. |
| `onChoose` | `VoidCallback?` | – | Open your picker here (file_selector, image_picker). Null disables. |
| `onRemove` | `ValueChanged<NdsUploadedFile>?` | – | Shows a remove button per file. |
| `chooseLabel / changeLabel / removeLabel` | `String` | Choose file / Change file / Remove | Button labels before and after a file is chosen. |
| `multiple` | `bool` | false | Lists several files. |
| `hint` | `String?` | – | File types and size limit. |
| `selectedAnnouncement` | `String Function(String name)?` | "<name> selected" | Announced when a file is chosen. |
| `behaviour` | `–` | – | After Remove, focus returns to Choose file. |

## Single file

The package draws the field; picking is up to your app.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FileUploadDefaultExample extends StatefulWidget {
  const FileUploadDefaultExample({super.key});

  @override
  State<FileUploadDefaultExample> createState() => _FileUploadDefaultExampleState();
}

class _FileUploadDefaultExampleState extends State<FileUploadDefaultExample> {
  final List<NdsUploadedFile> _files = [];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: NdsFileUpload(
      label: 'Upload your passport photograph',
      hint: 'JPG or PNG, up to 2 MB.',
      required: true,
      files: _files,
      onChoose: () => setState(() {
        _files
          ..clear()
          ..add(const NdsUploadedFile(name: 'passport-photo.jpg', details: 'JPG, 412 KB'));
      }),
      onRemove: (f) => setState(() => _files.remove(f)),
    ),
  );
}
```
