//  jappeos_settings, A GUI app for managing settings for JappeOS.
//  Copyright (C) 2026  The JappeOS team.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU Affero General Public License as
//  published by the Free Software Foundation, either version 3 of the
//  License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU Affero General Public License for more details.
//
//  You should have received a copy of the GNU Affero General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jappeos_services/jappeos_services.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' hide ColorScheme;

import '../../model/search_entry.dart';
import '../../providers/navigation_provider.dart';
import '../../utils/page_search_entries.dart';
import '../../widgets/disabled_image.dart';
import '../../widgets/list_tile.dart';
import '../../widgets/searchable_list_tile.dart';
import '../../widgets/settings_page_base.dart';

class AppearancePage extends StatefulWidget {
  static const kPage = NavItem.appearance;
  static final searchEntries = PageSearchEntries([
    SearchEntry(
      id: 'appearance-theme',
      page: kPage,
      section: 'Theme',
      title: '',
      description: 'Change your color-scheme.',
      keywords: ['theme', 'color', 'scheme', 'light', 'dark', 'mode'],
    ),
    SearchEntry(
      id: 'appearance-wallpaper',
      page: kPage,
      section: 'Wallpaper',
      title: '',
      description: 'Change your desktop wallpaper.',
      keywords: ['background', 'desktop', 'image', 'picture'],
    ),
    SearchEntry(
      id: 'appearance-wallpaper-random',
      page: kPage,
      section: 'Wallpaper',
      title: 'Use random wallpaper',
      description: 'Whether to randomly pick the wallpaper to use.',
      keywords: ['background', 'desktop', 'image', 'picture', 'random'],
    ),
  ]);

  const AppearancePage({super.key});

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  static const String kWallpaperPath = "/usr/share/backgrounds/";
  static const List<String> kSupportedWallpaperExtensions = ['jpg', 'jpeg', 'png'];
  final Map<String, GlobalKey> _searchEntryKeys = {};
  ColorScheme _currentColorScheme = ColorScheme.light;
  bool get _randomWallpaper => _wallpaperFile == null;
  bool _wallpaperHover = false;
  File? _wallpaperFallbackFile;
  File? _wallpaperFile;
  late final Future<void> _initWallpaperFuture;

  @override
  void initState() {
    super.initState();
    for (final entry in AppearancePage.searchEntries.entries.values) {
      _searchEntryKeys[entry.id] = GlobalKey();
    }
    _initWallpaperFuture = _initWallpaper();
  }

  Future<void> _initWallpaper() async {
    final wallpaper = context.read<DesktopSettingsService>().appearanceWallpaper;
    if (wallpaper.isEmpty) {
      await _setFallbackWallpaper(await _getRandomWallpaper());
    }
  }

  Future<void> _setFallbackWallpaper(File? file) async {
    if (file != null && !_isSupportedImageFormat(file.path)) {
      throw Exception("Unsupported image file.");
    }
    if (file != null && !await file.exists()) {
      throw Exception("File does not exist.");
    }
    if (!mounted) return;
    setState(() => _wallpaperFallbackFile = file);
  }

  Future<File?> _getRandomWallpaper() async {
    final dir = Directory(kWallpaperPath);

    if (!await dir.exists()) {
      debugPrint("Background directory does not exist: $kWallpaperPath");
      return null;
    }

    final imageFiles = await dir
        .list(recursive: true)
        .where((entity) => entity is File && _isSupportedImageFormat(entity.path))
        .map((entity) => entity as File)
        .toList();

    if (imageFiles.isEmpty) {
      debugPrint("No supported wallpaper images found in $kWallpaperPath");
      return null;
    }

    final random = Random();
    return imageFiles[random.nextInt(imageFiles.length)];
  }

  bool _isSupportedImageFormat(String path) {
    final supportedExtensions = kSupportedWallpaperExtensions.map((x) => ".$x");
    final lowerPath = path.toLowerCase();
    return supportedExtensions.any(lowerPath.endsWith);
  }

  Future<void> _setWallpaper(File? file) async {
    if (file != null && !_isSupportedImageFormat(file.path)) {
      throw Exception("Unsupported image file.");
    }
    if (file != null && !await file.exists()) {
      throw Exception("File does not exist.");
    }
    if (!mounted) return;
    await context.read<DesktopSettingsService>().setAppearanceWallpaper(
      file?.path ?? ""
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SettingsPageBase(
      page: AppearancePage.kPage,
      onGetSearchKey: (id) => _searchEntryKeys[id],
      services: [
        context.watch<DesktopSettingsService>()
      ],
      children: [
        _buildThemeTile(theme),
        _buildWallpaperTile(theme),
      ],
    );
  }

  Widget _buildThemeTile(ThemeData theme) {
    Widget el<T>(T value, String title, SvgPicture child) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 6 * theme.scaling,
        children: [
          RadioCard(
            value: value,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 180),
              child: child,
            ),
          ),
          Builder(
            builder: (context) {
              final theme = Theme.of(context);
              final group = Data.of<RadioGroupData<T>>(context);
              final isSelected = group.selectedItem == value;

              return Text(
                title,
                style: isSelected
                    ? theme.typography.bold
                    : theme.typography.normal,
              );
            },
          ),
        ],
      );
    }

    return Selector<DesktopSettingsService, ColorScheme?>(
      selector: (p0, p1) => p1.appearanceColorScheme,
      builder: (context, value, _) {
        if (value == null) return SizedBox.shrink();
        _currentColorScheme = value;
        return RadioGroup(
          value: _currentColorScheme.index,
          onChanged: (value) async {
            try {
              final settings = context.read<DesktopSettingsService>();
              await settings.setAppearanceColorScheme(ColorScheme.values[value]);
            } catch (e) {
              debugPrint("Failed to set color scheme: $e");
            }
          },
          child: ComponentTheme<RadioCardTheme>(
            data: const RadioCardTheme(
              padding: EdgeInsets.zero,
            ),
            child: SearchableListTileGroup(
              "appearance-theme",
              title: "Theme",
              children: [
                CustomListTile(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 12 * Theme.of(context).scaling,
                    children: [
                      el(0, "Light", SvgPicture.asset("assets/appearance/light.svg")),
                      el(1, "Dark", SvgPicture.asset("assets/appearance/dark.svg")),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildWallpaperTile(ThemeData theme) {
    return Selector<DesktopSettingsService, String>(
      selector: (p0, p1) => p1.appearanceWallpaper,
      builder: (context, value, _) {
        if (value.isEmpty) {
          _wallpaperFile = null;
        } else {
          _wallpaperFile = File(value);
          _wallpaperFallbackFile = _wallpaperFile;
        }
        return SearchableListTileGroup(
          "appearance-wallpaper",
          title: "Wallpaper",
          children: [
            SearchableListTile.withSwitch(
              "appearance-wallpaper-random",
              title: Text("Use random wallpaper"),
              subtitle: Text("Whether to randomly pick the wallpaper to use."),
              leading: const Icon(Icons.shuffle),
              value: _randomWallpaper,
              onChanged: (v) async {
                final wallpaper = v ? null : _wallpaperFallbackFile;
                try {
                  await _setWallpaper(wallpaper);
                } catch (e) {
                  debugPrint("Failed to set random wallpaper.");
                }
              },
            ),
            CustomListTile(
              enabled: !_randomWallpaper,
              child: _buildWallpaperPreview(theme),
            ),
          ],
        );
      }
    );
  }

  Widget _buildWallpaperPreview(ThemeData theme) {
    final height = 150 * theme.scaling;
    final stack = Stack(
      fit: StackFit.passthrough,
      children: [
        DisabledImage(
          disabled: _randomWallpaper,
          child: Image.file(
            _wallpaperFile ?? _wallpaperFallbackFile ?? File(""),
            height: height,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Text("This image cannot be viewed.").muted(),
            ),
          ),
        ),
        if (_wallpaperHover)
          Positioned(
            top: 8 * theme.scaling,
            right: 8 * theme.scaling,
            child: PrimaryButton(
              leading: Icon(Icons.folder_open),
              child: Text("Change..."),
              onPressed: () async {
                final file = await FilePicker.pickFile(
                  dialogTitle: "Pick a wallpaper",
                  initialDirectory: kWallpaperPath,
                  type: FileType.custom,
                  allowedExtensions: kSupportedWallpaperExtensions,
                  linuxOptions: LinuxOptions(lockParentWindow: true),
                );
                if (file == null) return;
                try {
                  await _setWallpaper(File.fromUri(file.uri));
                } catch (e) {
                  if (!mounted) return;
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("Error"),
                      leading: Icon(Icons.warning),
                      content: Text("Failed to change wallpaper: $e"),
                      actions: [
                        PrimaryButton(child: Text("Dismiss")),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
      ],
    );
    return Center(
      child: OutlinedContainer(
        height: height,
        padding: EdgeInsets.zero,
        child: FutureBuilder(
          future: _initWallpaperFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text("Failed to initialize wallpaper."),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: SizedBox.square(
                  dimension: 48 * theme.scaling,
                  child: CircularProgressIndicator(),
                ),
              );
            }
            return MouseRegion(
              onEnter: (_) => setState(() => _wallpaperHover = true),
              onExit: (_) => setState(() => _wallpaperHover = false),
              child: stack,
            );
          },
        ),
      ),
    );
  }
}