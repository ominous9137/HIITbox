import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

/// Het feestje na de laatste stap.
class FinishedView extends StatefulWidget {
  final String timerName;
  final VoidCallback onRestart;

  const FinishedView({
    super.key,
    required this.timerName,
    required this.onRestart,
  });

  @override
  State<FinishedView> createState() => _FinishedViewState();
}

class _FinishedViewState extends State<FinishedView> {
  final _confetti = ConfettiController(duration: const Duration(seconds: 10))
    ..play();

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.cyan,
      child: Stack(
        // Zonder dit wordt het vlak maar zo groot als de tekst.
        fit: StackFit.expand,
        children: [
          Center(
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
            ),
          ),
          SafeArea(
            // Vult het scherm op een telefoon en op een grote tablet.
            child: FractionallySizedBox(
              widthFactor: 0.8,
              heightFactor: 0.8,
              child: FittedBox(child: _buildText(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    const style = TextStyle(
        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Goed gedaan!', style: style.copyWith(fontSize: 34)),
        const SizedBox(height: 8),
        Text(widget.timerName, textAlign: TextAlign.center, style: style),
        const SizedBox(height: 40),
        FilledButton.icon(
          key: const Key('finish'),
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Terug'),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: widget.onRestart,
          icon: const Icon(Icons.restart_alt),
          label: const Text('Opnieuw'),
        ),
      ],
    );
  }
}
