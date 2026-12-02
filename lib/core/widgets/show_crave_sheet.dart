import 'package:flutter/material.dart';

import 'crave_sheet_frame.dart';

/// Opens [builder] as a bottom sheet in the standard cream frame. Every
/// question or small form in the app uses this instead of a floating dialog.
Future<T?> showCraveSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: CraveSheetFrame(child: builder(sheetContext)),
      ),
    );
