import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../models/inventory_item.dart';

/// ปุ่ม − / ช่องตัวเลข / ปุ่ม + / ป้ายหน่วย
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.step,
    required this.unit,
    required this.onChanged,
    this.enabled = true,
    this.hasError = false,
  });

  final double value;
  final double step;
  final String unit;
  final ValueChanged<double> onChanged;
  final bool enabled;
  final bool hasError;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  late final TextEditingController _controller =
      TextEditingController(text: formatQuantity(widget.value));

  @override
  void didUpdateWidget(covariant QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    final typed = double.tryParse(_controller.text) ?? 0;
    if (typed != widget.value) {
      _controller.text = formatQuantity(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _bump(double delta) {
    final next = (widget.value + delta).clamp(0, 99999).toDouble();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.enabled ? 1 : 0.55,
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            onPressed: widget.enabled ? () => _bump(-widget.step) : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
              onChanged: (t) => widget.onChanged(double.tryParse(t) ?? 0),
              decoration: appFieldDecoration(
                hasError: widget.hasError,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _StepButton(
            icon: Icons.add_rounded,
            onPressed: widget.enabled ? () => _bump(widget.step) : null,
          ),
          const SizedBox(width: 10),
          Container(
            constraints: const BoxConstraints(minWidth: 60),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.enabled ? AppColors.freshTint : AppColors.chipInactive,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              widget.unit,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: widget.enabled ? AppColors.freshText : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.chipInactive,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 26, color: AppColors.chipText),
        ),
      ),
    );
  }
}
