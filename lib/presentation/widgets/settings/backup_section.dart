import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/services/backup_service.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'glass_container.dart';
import 'settings_section_header.dart';

class BackupSection extends StatefulWidget {
  const BackupSection({super.key, required this.scheme});
  final ColorScheme scheme;

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  bool _busy = false;

  /// Runs one job at a time and reports a failure instead of hiding it.
  Future<void> _run(Future<void> Function(PlantViewModel vm) job) async {
    final loc = AppLocalizations.of(context)!;
    final PlantViewModel vm = context.read<PlantViewModel>();
    setState(() => _busy = true);
    try {
      await job(vm);
    } on FormatException {
      _show(loc.backupInvalid);
    } catch (e) {
      debugPrint('Backup failed: $e');
      _show(loc.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(PlantViewModel vm) async {
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Rect origin = box.localToGlobal(Offset.zero) & box.size;
    final DateTime now = DateTime.now();
    final File file = await BackupService(
      vm.storageService,
    ).create(vm.plants, now);
    final ShareResult result = await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/json')],
        sharePositionOrigin: origin,
      ),
    );
    if (result.status != ShareResultStatus.dismissed) {
      await vm.storageService.saveLastBackup(now);
    }
  }

  Future<void> _restore(PlantViewModel vm) async {
    final PlatformFile? file = await FilePicker.pickFile();
    if (file == null) return;
    final Backup backup = BackupService.parse(await file.xFile.readAsString());
    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(loc.backupConfirmTitle),
        content: Text(
          loc.backupConfirmBody(
            MaterialLocalizations.of(ctx).formatShortDate(backup.createdAt),
            backup.plants.length,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.backupReplace),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await BackupService(vm.storageService).restore(backup);
    await vm.loadPlants();
    _show(loc.backupRestored);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final PlantViewModel vm = context.watch<PlantViewModel>();
    final DateTime? last = vm.storageService.getLastBackup();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SettingsSectionHeader(
          label: loc.backup,
          icon: PlantIcons.backup,
          scheme: widget.scheme,
        ),
        const SizedBox(height: 10),
        GlassContainer(
          child: Material(
            type: MaterialType.transparency,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(22),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    loc.backupDesc,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                ListTile(
                  enabled: !_busy && vm.plants.isNotEmpty,
                  leading: const Icon(PlantIcons.fileUp, size: 22),
                  title: Text(loc.backupSave),
                  subtitle: Text(
                    last == null
                        ? loc.backupNever
                        : loc.backupLast(
                            MaterialLocalizations.of(
                              context,
                            ).formatShortDate(last),
                          ),
                  ),
                  onTap: () => _run(_save),
                ),
                const Divider(height: 1, indent: 56, endIndent: 16),
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(PlantIcons.restore, size: 22),
                  title: Text(loc.backupRestore),
                  onTap: () => _run(_restore),
                ),
                if (_busy) const LinearProgressIndicator(minHeight: 2),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
