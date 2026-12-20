import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/field_boundary.dart';
import '../theme/app_theme.dart';

class FieldSelector extends StatelessWidget {
  const FieldSelector({
    super.key,
    required this.fields,
    required this.onSelected,
  });

  // LocalFieldStorageService.dashboardFields places the active field first.
  final List<FieldBoundary> fields;
  final ValueChanged<String> onSelected;

  Future<void> _choose(BuildContext context) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder:
          (sheet) => SafeArea(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: fields.length + 1,
              itemBuilder: (_, index) {
                if (index == 0) {
                  return ListTile(
                    title: Text(
                      AppLocalizations.of(sheet)!.chooseField,
                      style: Theme.of(sheet).textTheme.titleLarge,
                    ),
                  );
                }
                final field = fields[index - 1];
                final center = field.center;
                return ListTile(
                  key: ValueKey(field.id),
                  selected: index == 1,
                  selectedColor: AppTheme.forestGreen,
                  leading: const Icon(Icons.grass),
                  title: Text(field.name),
                  subtitle: Text(
                    '${center.latitude.toStringAsFixed(5)}, ${center.longitude.toStringAsFixed(5)}',
                  ),
                  trailing: index == 1 ? const Icon(Icons.check_circle) : null,
                  onTap: () => Navigator.pop(sheet, field.id),
                );
              },
            ),
          ),
    );
    if (context.mounted && id != null && id != fields.first.id) onSelected(id);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final canChoose = fields.length > 1;
    return Material(
      color: const Color(0xffedf6e9),
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(
          fields.isEmpty ? Icons.my_location : Icons.grass,
          color: AppTheme.forestGreen,
        ),
        title: Text(
          fields.isEmpty ? loc.gpsSource : loc.activeField,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        subtitle:
            fields.isEmpty
                ? null
                : Text(
                  fields.first.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.forestGreen,
                  ),
                ),
        trailing: canChoose ? const Icon(Icons.expand_more) : null,
        onTap: canChoose ? () => _choose(context) : null,
      ),
    );
  }
}
