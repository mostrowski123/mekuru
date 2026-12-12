import 'package:flutter/widgets.dart';

/// The bottom system inset, for the end of a scroll view that sets its own
/// `padding`. Such a scroll view no longer adds the inset itself, so its last
/// items would end under Android's navigation bar on a pushed screen, or under
/// the glass tab bar on an iOS tab.
double scrollEndInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom;
