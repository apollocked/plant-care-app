import 'package:flutter/widgets.dart';

/// PlantCare's own icons, made by build.py.
///
/// Three styles share these names. To change the look of every icon, change
/// [_font] to 'PlantIconsLine', 'PlantIconsSolid' or 'PlantIconsShade'.
abstract final class PlantIcons {
  static const String _font = 'PlantIconsLine';

  /// Replaces: water_drop
  static const IconData water = IconData(0xe900, fontFamily: _font);

  /// Replaces: grass, 🧪
  static const IconData feed = IconData(0xe901, fontFamily: _font);

  /// Replaces: shower
  static const IconData mist = IconData(0xe902, fontFamily: _font);

  /// Replaces: rotate_right
  static const IconData rotate = IconData(0xe903, fontFamily: _font);

  /// Replaces: cleaning_services
  static const IconData wipe = IconData(0xe904, fontFamily: _font);

  /// Replaces: yard
  static const IconData repot = IconData(0xe905, fontFamily: _font);

  /// Replaces: task_alt
  static const IconData task = IconData(0xe906, fontFamily: _font);

  /// Replaces: local_florist, 🪴
  static const IconData plant = IconData(0xe907, fontFamily: _font);

  /// Replaces: eco, 🌿
  static const IconData leaf = IconData(0xe908, fontFamily: _font);

  /// Replaces: 🌿
  static const IconData sprig = IconData(0xe909, fontFamily: _font);

  /// Replaces: 🌱
  static const IconData sprout = IconData(0xe90a, fontFamily: _font);

  /// Replaces: 🚨
  static const IconData wilted = IconData(0xe90b, fontFamily: _font);

  /// Replaces: 🌟
  static const IconData bloom = IconData(0xe90c, fontFamily: _font);

  /// Replaces: add
  static const IconData add = IconData(0xe90d, fontFamily: _font);

  /// Replaces: add (new plant), ✨
  static const IconData addPlant = IconData(0xe90e, fontFamily: _font);

  /// Replaces: remove
  static const IconData remove = IconData(0xe90f, fontFamily: _font);

  /// Replaces: close
  static const IconData close = IconData(0xe910, fontFamily: _font);

  /// Replaces: check
  static const IconData check = IconData(0xe911, fontFamily: _font);

  /// Replaces: check_circle
  static const IconData checkCircle = IconData(0xe912, fontFamily: _font);

  /// Replaces: chevron_left, arrow_back
  static const IconData back = IconData(
    0xe913,
    fontFamily: _font,
    matchTextDirection: true,
  );

  /// Replaces: chevron_right, arrow_forward_ios
  static const IconData next = IconData(
    0xe914,
    fontFamily: _font,
    matchTextDirection: true,
  );

  /// Replaces: search
  static const IconData search = IconData(0xe915, fontFamily: _font);

  /// Replaces: edit
  static const IconData edit = IconData(0xe916, fontFamily: _font);

  /// Replaces: delete
  static const IconData delete = IconData(0xe917, fontFamily: _font);

  /// Replaces: swap_horiz
  static const IconData swap = IconData(0xe918, fontFamily: _font);

  /// Replaces: before and after handle
  static const IconData compare = IconData(0xe919, fontFamily: _font);

  /// Replaces: share
  static const IconData share = IconData(0xe91a, fontFamily: _font);

  /// Replaces: today
  static const IconData today = IconData(0xe91b, fontFamily: _font);

  /// Replaces: date_range, 📅
  static const IconData calendar = IconData(0xe91c, fontFamily: _font);

  /// Replaces: edit_calendar
  static const IconData calendarEdit = IconData(0xe91d, fontFamily: _font);

  /// Replaces: access_time, ⏰
  static const IconData clock = IconData(0xe91e, fontFamily: _font);

  /// Replaces: history
  static const IconData history = IconData(0xe91f, fontFamily: _font);

  /// Replaces: 🔁
  static const IconData repeat = IconData(0xe920, fontFamily: _font);

  /// Replaces: 📋
  static const IconData schedule = IconData(0xe921, fontFamily: _font);

  /// Replaces: notifications_active, 🔔
  static const IconData bell = IconData(0xe922, fontFamily: _font);

  /// Replaces: notifications_off, 🔕
  static const IconData bellOff = IconData(0xe923, fontFamily: _font);

  /// Replaces: warning_amber
  static const IconData warning = IconData(0xe924, fontFamily: _font);

  /// Replaces: info
  static const IconData info = IconData(0xe925, fontFamily: _font);

  /// Replaces: favorite, ❤️
  static const IconData heart = IconData(0xe926, fontFamily: _font);

  /// Replaces: wb_sunny, light_mode, ☀️
  static const IconData sun = IconData(0xe927, fontFamily: _font);

  /// Replaces: dark_mode
  static const IconData moon = IconData(0xe928, fontFamily: _font);

  /// Replaces: pets
  static const IconData paw = IconData(0xe929, fontFamily: _font);

  /// Replaces: warning_amber (pets)
  static const IconData pawOff = IconData(0xe92a, fontFamily: _font);

  /// Replaces: 🌡️
  static const IconData thermometer = IconData(0xe92b, fontFamily: _font);

  /// Replaces: pests
  static const IconData bug = IconData(0xe92c, fontFamily: _font);

  /// Replaces: lightbulb, 💡
  static const IconData tip = IconData(0xe92d, fontFamily: _font);

  /// Replaces: medical_services
  static const IconData doctor = IconData(0xe92e, fontFamily: _font);

  /// Replaces: luggage
  static const IconData holiday = IconData(0xe92f, fontFamily: _font);

  /// Replaces: menu_book
  static const IconData library = IconData(0xe930, fontFamily: _font);

  /// Replaces: photo_camera, 📷
  static const IconData camera = IconData(0xe931, fontFamily: _font);

  /// Replaces: add_a_photo
  static const IconData addPhoto = IconData(0xe932, fontFamily: _font);

  /// Replaces: photo_library
  static const IconData gallery = IconData(0xe933, fontFamily: _font);

  /// Replaces: broken_image
  static const IconData photoBroken = IconData(0xe934, fontFamily: _font);

  /// Replaces: badge
  static const IconData nameTag = IconData(0xe935, fontFamily: _font);

  /// Replaces: save
  static const IconData backup = IconData(0xe936, fontFamily: _font);

  /// Replaces: upload_file
  static const IconData fileUp = IconData(0xe937, fontFamily: _font);

  /// Replaces: restore
  static const IconData restore = IconData(0xe938, fontFamily: _font);

  /// Replaces: settings, ⚙️
  static const IconData settings = IconData(0xe939, fontFamily: _font);

  /// Replaces: palette
  static const IconData palette = IconData(0xe93a, fontFamily: _font);

  /// Replaces: translate
  static const IconData translate = IconData(0xe93b, fontFamily: _font);

  /// Replaces: language
  static const IconData language = IconData(0xe93c, fontFamily: _font);

  /// Replaces: privacy_tip
  static const IconData privacy = IconData(0xe93d, fontFamily: _font);

  /// Replaces: widgets
  static const IconData widget = IconData(0xe93e, fontFamily: _font);

  /// Replaces: 📊
  static const IconData chart = IconData(0xe93f, fontFamily: _font);

  /// Replaces: grid of plants
  static const IconData garden = IconData(0xe940, fontFamily: _font);

  /// Replaces: yellow leaves
  static const IconData signYellow = IconData(0xe941, fontFamily: _font);

  /// Replaces: brown tips
  static const IconData signBrown = IconData(0xe942, fontFamily: _font);

  /// Replaces: drooping
  static const IconData signDroop = IconData(0xe943, fontFamily: _font);

  /// Replaces: tiny flies
  static const IconData signFlies = IconData(0xe944, fontFamily: _font);

  /// Replaces: long, pale stems
  static const IconData signLeggy = IconData(0xe945, fontFamily: _font);

  /// Replaces: webs or sticky spots
  static const IconData signPests = IconData(0xe946, fontFamily: _font);

  /// Replaces: 🎉
  static const IconData party = IconData(0xe947, fontFamily: _font);

  /// Replaces: circle
  static const IconData dot = IconData(0xe948, fontFamily: _font);
}
