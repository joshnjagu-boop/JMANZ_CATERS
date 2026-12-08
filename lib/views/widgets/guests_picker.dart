import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../configs/app_colors.dart';

class GuestsPicker extends StatefulWidget {
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  const GuestsPicker({
    super.key,
    required this.value,
    required this.min,
    required this.onChanged,
  });

  @override
  State<GuestsPicker> createState() => _GuestsPickerState();
}

class _GuestsPickerState extends State<GuestsPicker> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.value}');
  }

  @override
  void didUpdateWidget(GuestsPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (int.tryParse(_ctrl.text) != widget.value) {
      _ctrl.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _set(int v) {
    final value = v < 1 ? 1 : (v > 5000 ? 5000 : v);
    _ctrl.text = '$value';
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              icon: const Icon(Icons.remove),
              onPressed: widget.value > 1 ? () => _set(widget.value - 1) : null,
            ),
            SizedBox(
              width: 90,
              child: TextField(
                controller: _ctrl,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (t) {
                  final v = int.tryParse(t);
                  if (v != null && v > 0) {
                    widget.onChanged(v > 5000 ? 5000 : v);
                  }
                },
              ),
            ),
            IconButton.filledTonal(
              icon: const Icon(Icons.add),
              onPressed: () => _set(widget.value + 1),
            ),
            const SizedBox(width: 10),
            const Text('guests', style: TextStyle(color: AppColors.grey)),
          ],
        ),
        if (widget.min > 1 && widget.value < widget.min)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Charged at a minimum of ${widget.min} guests.',
              style: const TextStyle(color: AppColors.orange, fontSize: 12.5),
            ),
          ),
      ],
    );
  }
}
