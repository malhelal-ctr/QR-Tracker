import 'package:flutter/material.dart';

import '../../../core/data/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/date_row.dart';
import '../../../core/widgets/field_label.dart';
import '../../../core/widgets/stepper_field.dart';

/// Simple stock workflow: opening count, lids printed, or production completed.
class MovementForm extends StatefulWidget {
  const MovementForm({
    super.key,
    required this.type,
    required this.date,
    required this.onTypeChanged,
    required this.onPickDate,
    required this.onSave,
  });

  final StockMoveType type;
  final DateTime date;
  final ValueChanged<StockMoveType> onTypeChanged;
  final VoidCallback onPickDate;
  final Future<bool> Function(String quantity, String unprinted, String printed) onSave;

  @override
  State<MovementForm> createState() => _MovementFormState();
}

class _MovementFormState extends State<MovementForm> {
  final _qty = TextEditingController();
  final _unprinted = TextEditingController();
  final _printed = TextEditingController();

  @override
  void dispose() {
    _qty.dispose();
    _unprinted.dispose();
    _printed.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (await widget.onSave(_qty.text, _unprinted.text, _printed.text)) {
      _qty.clear();
      _unprinted.clear();
      _printed.clear();
      if (mounted) FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOpening = widget.type == StockMoveType.openingStock;
    final isPrinting = widget.type == StockMoveType.printed;
    final color = isOpening ? C.primary : isPrinting ? C.success : C.warning;
    final button = isOpening ? 'Save starting stock' : isPrinting ? 'Record lids printed' : 'Record production';

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Update stock', icon: Icons.edit_note),
          DropdownButtonFormField<StockMoveType>(
            value: widget.type,
            decoration: const InputDecoration(labelText: 'What are you recording?'),
            items: const [
              DropdownMenuItem(value: StockMoveType.openingStock, child: Text('Starting stock')),
              DropdownMenuItem(value: StockMoveType.printed, child: Text('Lids printed')),
              DropdownMenuItem(value: StockMoveType.production, child: Text('Production')),
            ],
            onChanged: (value) {
              if (value != null) widget.onTypeChanged(value);
            },
          ),
          SizedBox(height: 14.r),
          DateRow(label: 'Date', date: widget.date, onTap: widget.onPickDate, iconColor: color),
          SizedBox(height: 16.r),
          if (isOpening) ...[
            const FieldLabel('Unprinted lids in stock'),
            StepperField(controller: _unprinted, color: C.primary, step: 1000),
            SizedBox(height: 14.r),
            const FieldLabel('Printed QR lids in stock'),
            StepperField(controller: _printed, color: C.success, step: 1000),
          ] else ...[
            FieldLabel(isPrinting ? 'Number of lids printed' : 'Finished containers produced'),
            StepperField(controller: _qty, color: color, step: 100),
          ],
          SizedBox(height: 16.r),
          BigButton(label: button, icon: Icons.check_circle_outline, style: isPrinting ? BigButtonStyle.success : BigButtonStyle.primary, onPressed: _save),
        ],
      ),
    );
  }
}
