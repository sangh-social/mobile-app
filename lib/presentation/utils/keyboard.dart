import 'package:flutter/widgets.dart';

/// Closes the keyboard and keeps it closed. Call it before the fields become
/// read-only: a field that still has the focus opens the keyboard again when that
/// ends, and the keyboard would hide what went wrong.
void closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
