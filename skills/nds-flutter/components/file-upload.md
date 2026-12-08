# File upload

Lets people attach a file from their device.

NDS spec: `file-upload`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/file-upload/

## Guidance

- Say which file types and the size limit in the hint.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Says what to upload. |
| `files` | `List<NdsUploadedFile>` | – | Name and details of chosen files. |
| `onChoose` | `VoidCallback?` | – | Open your picker here (file_selector, image_picker). Null disables. |
| `onRemove` | `ValueChanged<NdsUploadedFile>?` | – | Shows a remove button per file. |
| `multiple` | `bool` | false | Lists several files. |
| `hint` | `String?` | – | File types and size limit. |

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
  Widget build(BuildContext context) {
    return ConstrainedBox(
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
}
```
