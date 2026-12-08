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

import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../model/search_entry.dart';
import '../../providers/navigation_provider.dart';
import '../../utils/page_search_entries.dart';
import '../../widgets/list_tile.dart';
import '../../widgets/searchable_list_tile.dart';
import '../../widgets/settings_page_base.dart';

class NetworkPage extends StatefulWidget {
  static const kPage = NavItem.network;
  static final searchEntries = PageSearchEntries([
    SearchEntry(
      id: 'network-airplanemode',
      page: kPage,
      section: '',
      title: 'Airplane Mode',
      description: 'Disables Wi-Fi, Bluetooth and mobile broadband.',
      keywords: ['airplane', 'wifi', 'bluetooth', 'broadband'],
    ),
    SearchEntry(
      id: 'network-wifi',
      page: kPage,
      section: 'Wi-Fi',
      title: '',
      description: 'Manage Wi-Fi settings.',
      keywords: ['wifi', 'network', 'internet', 'connect'],
    ),
    SearchEntry(
      id: 'network-wifi-saved',
      page: kPage,
      section: 'Wi-Fi',
      title: 'Saved Networks',
      description: 'View saved Wi-Fi networks.',
      keywords: ['wifi', 'network', 'connect', 'saved'],
    ),
    SearchEntry(
      id: 'network-wifi-hidden',
      page: kPage,
      section: 'Wi-Fi',
      title: 'Connect to Hidden Network...',
      description: 'Connect to a hidden Wi-Fi network.',
      keywords: ['wifi', 'network', 'connect', 'saved'],
    ),
    SearchEntry(
      id: 'network-wifi-hotspot',
      page: kPage,
      section: 'Wi-Fi',
      title: 'Turn On Wi-Fi Hotspot...',
      description: 'Turn on the Wi-Fi hotspot.',
      keywords: ['wifi', 'network', 'connect', 'hotspot'],
    ),
  ]);

  const NetworkPage({super.key});

  @override
  State<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage> {
  final Map<String, GlobalKey> _searchEntryKeys = {};

  @override
  void initState() {
    super.initState();
    for (final entry in NetworkPage.searchEntries.entries.values) {
      _searchEntryKeys[entry.id] = GlobalKey();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPageBase(
      page: NetworkPage.kPage,
      onGetSearchKey: (id) => _searchEntryKeys[id],
      children: [
        ListTileGroup(
          children: [
            SearchableListTile.withSwitch(
              "network-airplanemode",
              title: Text("Airplane Mode"),
              subtitle: Text("Disables Wi-Fi, Bluetooth and mobile broadband."),
              leading: const Icon(Icons.airplanemode_active),
              value: false,
              onChanged: (v) async {
                try {
                  // TODO
                } catch (e) {
                  debugPrint("Failed to set random wallpaper.");
                }
              },
            ),
          ],
        ),
        SearchableListTileGroup(
          'network-wifi',
          title: "Wi-Fi",
          trailing: Switch(
            value: true,
            onChanged: (value) {},
          ),
          children: [
            SearchableListTile(
              "network-wifi-saved",
              title: Text("Saved Networks"),
              //subtitle: Text("View saved Wi-Fi networks."),
              leading: const Icon(Icons.save),
              trailing: const Icon(Icons.keyboard_arrow_right),
            ),
            SearchableListTile(
              "network-wifi-hidden",
              title: Text("Connect to Hidden Network..."),
              //subtitle: Text("Connect to a hidden Wi-Fi network."),
              leading: const Icon(Icons.wifi_lock),
              trailing: const Icon(Icons.keyboard_arrow_right),
            ),
            SearchableListTile(
              "network-wifi-hotspot",
              title: Text("Turn On Wi-Fi Hotspot..."),
              //subtitle: Text("Turn on the Wi-Fi hotspot."),
              leading: const Icon(Icons.wifi_tethering),
              trailing: const Icon(Icons.keyboard_arrow_right),
            ),
          ],
        ),
        ListTileGroup(
          children: [
            ListTile(
              title: Text("Network 1"),
              leading: const Icon(Icons.wifi),
            ),
            ListTile(
              title: Text("Network 2"),
              leading: const Icon(Icons.wifi),
            ),
            ListTile(
              title: Text("Network 3"),
              leading: const Icon(Icons.wifi),
            ),
          ],
        ),
      ],
    );
  }
}