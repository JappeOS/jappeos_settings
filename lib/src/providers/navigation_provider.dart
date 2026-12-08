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

import '../model/navigation_destination.dart';

class NavigationProvider extends ChangeNotifier {
  final List<NavigationDestination> _history = [
    NavigationDestination(NavItem.values.first)
  ];
  int _pointInHistory = 0;

  NavigationDestination get current => _history[_pointInHistory];
  set current(NavigationDestination value) {
    navigateTo(value.page, settingId: value.settingId);
  }

  String get valueKey => current.page.toString();
  bool get canGoBack => _pointInHistory > 0;
  bool get canGoForward => _pointInHistory < _history.length - 1;

  void navigateTo(NavItem page, {String? settingId}) {
    final next = NavigationDestination(
      page,
      settingId: settingId,
    );

    if (next == current) return;

    _history.removeRange(_pointInHistory + 1, _history.length);
    _history.add(next);
    _pointInHistory = _history.length - 1;

    notifyListeners();
  }

  void goBack() {
    if (!canGoBack) return;

    _pointInHistory--;
    notifyListeners();
  }

  void goForward() {
    if (!canGoForward) return;

    _pointInHistory++;
    notifyListeners();
  }

  String getTitle(NavItem item) {
    switch (item) {
      case NavItem.network:
        return "Network";
      case NavItem.appearance:
        return "Appearance";
    }
  }

  IconData getIcon(NavItem item) {
    switch (item) {
      case NavItem.network:
        return Icons.wifi;
      case NavItem.appearance:
        return Icons.color_lens;
    }
  }
}

enum NavItem {
  network,
  appearance,
}