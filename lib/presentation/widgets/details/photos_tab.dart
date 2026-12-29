import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

class PhotosTab extends StatefulWidget {
  const PhotosTab({super.key, required this.plant, required this.vm});
  final PlantModel plant;
  final PlantViewModel vm;

  @override
  State<PhotosTab> createState() => _PhotosTabState();
}

class _PhotosTabState extends State<PhotosTab> {
  /// The photo compared with the newest one; the oldest until one is tapped.
  PlantPhoto? _picked;
  double _split = 0.5;

  // shortcut: if Android closes the app while the camera is open, that photo is
  // lost; call ImagePicker.retrieveLostData on launch if people report it.
  Future<void> _add() async {
    final loc = AppLocalizations.of(context)!;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(loc.takePhoto),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(loc.chooseFromGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
        requestFullMetadata: false,
      );
      if (image != null) await widget.vm.addPhoto(widget.plant.id, image.path);
    } on Exception catch (e) {
      debugPrint('Could not add photo: $e');
      messenger.showSnackBar(SnackBar(content: Text(loc.photoFailed)));
    }
  }

  Future<void> _delete(PlantPhoto photo) async {
    final loc = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(loc.deletePhoto),
        content: Text(loc.deletePhotoConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _picked = null);
    await widget.vm.deletePhoto(widget.plant.id, photo);
  }

  Widget _image(PlantPhoto photo) => Image.file(
    widget.vm.storageService.photoFile(photo.file),
    fit: BoxFit.cover,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) =>
        const Center(child: Icon(Icons.broken_image_outlined)),
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final List<PlantPhoto> photos = widget.plant.photos;
    final PlantPhoto? newest = photos.lastOrNull;
    final PlantPhoto? before = photos.contains(_picked)
        ? _picked
        : photos.firstOrNull;
    final bool comparing = before != newest;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: <Widget>[
        if (newest == null || before == null)
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: <Widget>[
                Icon(
                  Icons.photo_camera_outlined,
                  size: 40,
                  color: scheme.primary,
                ),
                const SizedBox(height: 12),
                Text(loc.photosEmptyTitle, style: text.titleMedium),
                const SizedBox(height: 6),
                Text(
                  loc.photosEmptyBody,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium,
                ),
              ],
            ),
          )
        else ...<Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  _image(newest),
                  if (comparing)
                    ClipRect(
                      clipper: _StartClipper(
                        _split,
                        Directionality.of(context),
                      ),
                      child: _image(before),
                    ),
                  if (comparing)
                    Align(
                      alignment: AlignmentDirectional(_split * 2 - 1, 0),
                      child: Container(width: 3, color: Colors.white),
                    ),
                  if (comparing)
                    PositionedDirectional(
                      start: 10,
                      bottom: 10,
                      child: _DateTag(dates.formatShortDate(before.takenAt)),
                    ),
                  PositionedDirectional(
                    end: 10,
                    bottom: 10,
                    child: _DateTag(dates.formatShortDate(newest.takenAt)),
                  ),
                ],
              ),
            ),
          ),
          if (comparing)
            Semantics(
              label: loc.photosCompare,
              child: Slider(
                value: _split,
                onChanged: (double v) => setState(() => _split = v),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int i) {
                final PlantPhoto photo = photos[i];
                return Stack(
                  children: <Widget>[
                    Semantics(
                      button: true,
                      label: dates.formatFullDate(photo.takenAt),
                      child: GestureDetector(
                        onTap: () => setState(() => _picked = photo),
                        child: Container(
                          width: 92,
                          clipBehavior: Clip.antiAlias,
                          foregroundDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: photo == before
                                ? Border.all(color: scheme.primary, width: 3)
                                : null,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Image.file(
                            widget.vm.storageService.photoFile(photo.file),
                            fit: BoxFit.cover,
                            cacheWidth: 280,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: IconButton(
                        tooltip: loc.deletePhoto,
                        onPressed: () => _delete(photo),
                        icon: const CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.add_a_photo_outlined, size: 20),
          label: Text(loc.addPhoto),
        ),
      ],
    );
  }
}

/// Shows only the leading [fraction] of the child, in reading direction.
class _StartClipper extends CustomClipper<Rect> {
  const _StartClipper(this.fraction, this.direction);
  final double fraction;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => direction == TextDirection.ltr
      ? Rect.fromLTWH(0, 0, size.width * fraction, size.height)
      : Rect.fromLTWH(
          size.width * (1 - fraction),
          0,
          size.width * fraction,
          size.height,
        );

  @override
  bool shouldReclip(_StartClipper old) =>
      old.fraction != fraction || old.direction != direction;
}

class _DateTag extends StatelessWidget {
  const _DateTag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      label,
      style: const TextStyle(color: Colors.white, fontSize: 12),
    ),
  );
}
