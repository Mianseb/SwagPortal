import 'package:flutter/widgets.dart';

/// Localization integration point retained for future translations.
/// Until translation content is supplied, all UI copy safely falls back to
/// its English source string. Add locale dictionaries here when ready.
extension AppTranslation on BuildContext {
  String tr(String english) => english;
}
