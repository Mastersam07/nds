import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

/// How the docs set code. JetBrains Mono, whatever the page font is.
abstract final class CodeStyle {
  static final String? family = GoogleFonts.jetBrainsMono().fontFamily;

  static final TextStyle block = TextStyle(fontFamily: family, fontSize: 13, height: 1.6);

  static final TextStyle inline = TextStyle(fontFamily: family, fontSize: 13);
}
