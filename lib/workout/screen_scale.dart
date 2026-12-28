import 'package:flutter/widgets.dart';

/// Hoeveel groter tekst mag op dit scherm: 1 op een telefoon, tot 2 op een
/// grote tablet.
double screenScale(BuildContext context) =>
    (MediaQuery.sizeOf(context).shortestSide / 412).clamp(1.0, 2.0);
