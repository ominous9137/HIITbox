import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:hiitbox/workout/screen_scale.dart';
import 'package:hiitbox/workout/step_text.dart';

/// Toont de tekst boven de teller, zo groot als past binnen zijn plaats. Komt
/// er een andere tekst, dan krimpt de oude weg terwijl de nieuwe groeit.
class StepTextView extends StatelessWidget {
  final StepText content;

  const StepTextView(this.content, {super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.4, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final scale = screenScale(context);
    final (fontSize, maxLines) = switch (content.room) {
      TextRoom.small => (36.0, 1),
      TextRoom.medium => (60.0, 2),
      TextRoom.large => (120.0, _maxLinesFor(content.text)),
    };
    return Padding(
      key: ValueKey(content.text),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (content.above.isNotEmpty) _line(content.above, 20 * scale),
          Flexible(
            child: _line(
              content.text,
              fontSize * scale,
              key: const Key('step-text'),
              maxLines: maxLines,
              bold: true,
            ),
          ),
          if (content.below.isNotEmpty) _line(content.below, 26 * scale),
        ],
      ),
    );
  }

  Widget _line(String text, double fontSize,
      {Key? key, int maxLines = 1, bool bold = false}) {
    return AutoSizeText(
      text,
      key: key,
      maxLines: maxLines,
      minFontSize: 16,
      wrapWords: false,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      textScaleFactor: 1,
      style: TextStyle(
        color: Colors.white,
        // Hele getallen: AutoSizeText verkleint per stap van 1.
        fontSize: fontSize.roundToDouble(),
        fontWeight: bold ? FontWeight.bold : null,
        height: 1.05,
      ),
    );
  }

  /// Een spreuk is langer dan een naam en mag over meer regels lopen.
  int _maxLinesFor(String text) => text.length > 24 ? 4 : 2;
}
