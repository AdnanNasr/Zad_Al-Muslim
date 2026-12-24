import 'package:material_ui/material_ui.dart';

extension ColorExt on BuildContext{
  // get color schema
  ColorScheme get color => Theme.of(this).colorScheme;
}
