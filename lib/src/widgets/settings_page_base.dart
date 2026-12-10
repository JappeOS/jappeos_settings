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

import 'package:jappeos_services/jappeos_services.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../providers/navigation_provider.dart';
import 'feedback_state.dart';
import 'search_consumer.dart';

class SettingsPageBase extends StatefulWidget {
  final NavItem page;
  final GlobalKey? Function(String id) onGetSearchKey;
  final List<Service> services;
  final List<Widget> children;

  const SettingsPageBase({
    super.key,
    required this.page,
    required this.onGetSearchKey,
    this.services = const [],
    required this.children,
  });

  @override
  State<SettingsPageBase> createState() => _SettingsPageBaseState();
}

class _SettingsPageBaseState extends State<SettingsPageBase> {
  _SettingsPageState state = _SettingsPageState.loading;

  @override
  void initState() {
    super.initState();
    for (final service in widget.services) {
      service.addListener(_onProviderChanged);
    }
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _onProviderChanged(),
    );
  }

  void _onProviderChanged() {
    setState(() {
      if (widget.services.any((x) => x.status == ServiceStatus.loading)) {
        state = _SettingsPageState.loading;
      } else if (widget.services.any((x) => x.status == ServiceStatus.failed)) {
        state = _SettingsPageState.failed;
      } else if (widget.services.any((x) => x.status == ServiceStatus.unavailable
          || x.status == ServiceStatus.disposed)) {
        state = _SettingsPageState.unavailable;
      } else {
        state = _SettingsPageState.ready;
      }
    });
  }

  @override
  void dispose() {
    for (final service in widget.services) {
      service.removeListener(_onProviderChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SearchConsumer(
      page: widget.page,
      onGetKey: (id) => widget.onGetSearchKey(id),
      child: _buildStatusWrapper(
        SingleChildScrollView(
          child: Column(
            children: widget.children,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusWrapper(Widget readyChild) {
    final theme = Theme.of(context);
    switch (state) {
      case _SettingsPageState.unavailable:
        return Center(
          child: FeedbackState(
            icon: Icons.block,
            iconForeground: Colors.yellow,
            title: "Service unavailable",
            description: "One or more of the required services are unavailable.",
          ),
        );
      case _SettingsPageState.failed:
        return Center(
          child: FeedbackState(
            icon: Icons.warning,
            iconForeground: Colors.red,
            title: "Service failed to load",
            description: "One or more of the required services failed to load.",
          ),
        );
      case _SettingsPageState.loading:
        return Center(
          child: SizedBox.square(
            dimension: 48 * theme.scaling,
            child: CircularProgressIndicator(),
          ),
        );
      default:
        return readyChild;
    }
  }
}

enum _SettingsPageState { unavailable, failed, loading, ready }