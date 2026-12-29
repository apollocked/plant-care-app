import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/add/form_helpers.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

class TasksCard extends StatelessWidget {
  const TasksCard({super.key, required this.plant, required this.vm});
  final PlantModel plant;
  final PlantViewModel vm;

  CareTask? _task(String id) =>
      plant.tasks.where((CareTask t) => t.id == id).firstOrNull;

  Future<void> _toggle(String type, bool on) async {
    plant.tasks.removeWhere((CareTask t) => t.id == type);
    if (on) {
      plant.tasks.add(
        CareTask(id: type, intervalDays: CareType.optional[type]!),
      );
    }
    await vm.updatePlant(plant);
  }

  Future<void> _edit(BuildContext context, CareTask? task) async {
    final ({String name, int days})? result =
        await showDialog<({String name, int days})>(
          context: context,
          builder: (_) => _TaskDialog(task: task),
        );
    if (result == null) return;
    if (task == null) {
      plant.tasks.add(
        CareTask(
          id: 'c${DateTime.now().microsecondsSinceEpoch}',
          name: result.name,
          intervalDays: result.days,
        ),
      );
    } else {
      task.intervalDays = result.days;
      if (task.name != null) task.name = result.name;
    }
    await vm.updatePlant(plant);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return GlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            loc.careTasks,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          for (final String type in CareType.optional.keys)
            _TaskRow(
              type: type,
              title: taskName(loc, type, null),
              task: _task(type),
              onEdit: (CareTask t) => _edit(context, t),
              onDone: () => _done(context, type),
              trailing: Semantics(
                label: taskName(loc, type, null),
                child: Switch(
                  value: _task(type) != null,
                  onChanged: (bool on) => _toggle(type, on),
                ),
              ),
            ),
          for (final CareTask t in plant.tasks.where(
            (CareTask t) => t.name != null,
          ))
            _TaskRow(
              type: t.id,
              title: t.name!,
              task: t,
              onEdit: (CareTask t) => _edit(context, t),
              onDone: () => _done(context, t.id),
              trailing: IconButton(
                tooltip: loc.remove,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                onPressed: () {
                  plant.tasks.remove(t);
                  vm.updatePlant(plant);
                },
              ),
            ),
          Center(
            child: TextButton.icon(
              onPressed: () => _edit(context, null),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(loc.taskAdd),
            ),
          ),
        ],
      ),
    );
  }

  void _done(BuildContext context, String type) => logCare(
    context,
    plant.careItems.firstWhere((CareItem i) => i.type == type),
  );
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.type,
    required this.title,
    required this.task,
    required this.onEdit,
    required this.onDone,
    required this.trailing,
  });

  final String type;
  final String title;
  final CareTask? task;
  final ValueChanged<CareTask> onEdit;
  final VoidCallback onDone;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final CareTask? active = task;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: active == null ? null : () => onEdit(active),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            CareIconBox(type: type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: text.titleSmall),
                  Text(
                    active == null
                        ? loc.taskOff
                        : intervalLabel(loc, active.intervalDays),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            if (active != null)
              IconButton(
                tooltip: loc.done,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 22),
                color: Theme.of(context).colorScheme.primary,
                onPressed: onDone,
              ),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// Edits [task], or creates a custom one when it is null.
class _TaskDialog extends StatefulWidget {
  const _TaskDialog({required this.task});
  final CareTask? task;

  @override
  State<_TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<_TaskDialog> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.task?.name,
  );
  late final TextEditingController _days = TextEditingController(
    text: '${widget.task?.intervalDays ?? 7}',
  );

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      name: _name.text.trim(),
      days: int.parse(_days.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final CareTask? task = widget.task;
    final bool named = task == null || task.name != null;
    return AlertDialog(
      title: Text(
        task == null ? loc.taskAdd : taskName(loc, task.id, task.name),
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (named) ...<Widget>[
              TextFormField(
                controller: _name,
                maxLength: 40,
                decoration: InputDecoration(labelText: loc.taskNameLabel),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? loc.validatorEnterName
                    : null,
              ),
              const SizedBox(height: 8),
            ],
            TextFormField(
              controller: _days,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: loc.taskEvery,
                suffixText: loc.suffixDays,
              ),
              validator: (String? v) => validatePositiveInt(v, loc),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(loc.cancel),
        ),
        ElevatedButton(onPressed: _save, child: Text(loc.saveChanges)),
      ],
    );
  }
}
