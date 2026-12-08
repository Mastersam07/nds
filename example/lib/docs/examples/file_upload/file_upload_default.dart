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
