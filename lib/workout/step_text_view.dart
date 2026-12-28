import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:hiitbox/workout/screen_scale.dart';
import 'package:hiitbox/workout/step_text.dart';

/// Toont de tekst boven de teller, zo groot als past binnen zijn plaats.
class StepTextView extends StatelessWidget {
  final StepText content;

  const StepTextView(this.content, {super.key});

  @override
  Widget build(BuildContext context) {
    final scale = screenScale(context);
    final (fontSize, maxLines) = switch (content.room) {
      TextRoom.small => (36.0, 1),
      TextRoom.medium => (60.0, 2),
      TextRoom.large => (120.0, _maxLinesFor(content.text)),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (content.label.isNotEmpty)
            Text(
              content.label,
              textScaler: TextScaler.noScaling,
              style: TextStyle(color: Colors.white, fontSize: 20 * scale),
            ),
          Flexible(
            child: AutoSizeText(
              content.text,
              key: const Key('step-text'),
              maxLines: maxLines,
              minFontSize: 16,
              wrapWords: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                // Hele getallen: AutoSizeText verkleint per stap van 1.
                fontSize: (fontSize * scale).roundToDouble(),
                fontWeight: FontWeight.bold,
                height: 1.05,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Een spreuk is langer dan een naam en mag over meer regels lopen.
  int _maxLinesFor(String text) => text.length > 24 ? 4 : 2;
}
