import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/pages/doctor_page.dart';
import 'package:plant_care_app/presentation/pages/holiday_page.dart';
import 'package:plant_care_app/presentation/pages/today_page.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

class HomeShortcuts extends StatelessWidget {
  const HomeShortcuts({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Shortcut(PlantIcons.today, loc.today, const TodayPage()),
          const SizedBox(width: 8),
          _Shortcut(PlantIcons.doctor, loc.plantDoctor, const DoctorPage()),
          const SizedBox(width: 8),
          _Shortcut(PlantIcons.holiday, loc.holidaySheet, const HolidayPage()),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.icon, this.label, this.page);
  final IconData icon;
  final String label;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Tile(
        tone: AppColors.fieldTone(Theme.of(context).brightness),
        radius: 18,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => page),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
