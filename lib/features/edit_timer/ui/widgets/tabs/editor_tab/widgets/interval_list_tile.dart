import 'package:flutter/material.dart';
import 'package:openhiit/core/models/interval_display_model.dart';
import 'package:openhiit/core/models/timer_type.dart';
import 'package:openhiit/core/utils/interval_display.dart';

class IntervalListTile extends StatefulWidget {
  final IntervalDisplayModel interval;
  final Color backgroundColor;
  final ValueChanged<String>? onNameChanged; // callback for text changes
  final String? formFieldKey;
  final String? initialName;

  const IntervalListTile({
    super.key,
    required this.interval,
    required this.backgroundColor,
    this.onNameChanged,
    this.formFieldKey,
    this.initialName,
  });

  @override
  State<IntervalListTile> createState() => _IntervalListTileState();
}

class _IntervalListTileState extends State<IntervalListTile> {
  late final nameController =
      TextEditingController(text: widget.initialName ?? widget.interval.name);

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final interval = widget.interval;
    final textScaler = MediaQuery.of(context).textScaler;
    final isActive = interval.activeIndex != 0;

    return Padding(
        padding: const EdgeInsets.all(5),
        child: Container(
          decoration: BoxDecoration(
            color: widget.backgroundColor, // background color of the tile
            borderRadius: BorderRadius.circular(12), // round the corners
          ),
          child: ListTile(
            leading: SizedBox(
              width: textScaler.scale(40), // reserve space
              child: isActive
                  ? Text(
                      interval.activeIndex.toString(),
                      style: TextStyle(
                          fontSize: textScaler.scale(24),
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    )
                  : null,
            ),
            title: isActive
                ? TextFormField(
                    key: Key(widget.formFieldKey ??
                        'interval-${interval.activeIndex}'),
                    controller: nameController,
                    onChanged: widget.onNameChanged,
                    textInputAction: TextInputAction.next,
                    onTap: () {
                      // Typing replaces the default name.
                      if (nameController.text == TimerType.defaultActivity) {
                        nameController.selection = const TextSelection(
                            baseOffset: 0,
                            extentOffset: TimerType.defaultActivity.length);
                      }
                    },
                    textCapitalization: TextCapitalization.words,
                    style: TextStyle(
                        fontSize: (24 - (interval.name.length * 0.5))
                            .clamp(12, 24) // don’t shrink below 12, max 24
                            .toDouble(),
                        color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color.fromARGB(51, 0, 0, 0),
                      suffix: const Icon(
                        Icons.edit,
                        size: 20,
                        color: Colors.white70,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: 25,
                        minHeight: 0,
                      ),
                      contentPadding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  )
                : Text(
                    interval.name,
                    style: TextStyle(
                        fontSize: textScaler.scale(24), color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: Text(
              intervalSecondsDisplay(interval.seconds, interval.showMinutes),
              style: TextStyle(
                  fontSize: textScaler.scale(24), color: Colors.white),
            ),
          ),
        ));
  }
}
