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

class HighlightedText extends StatelessWidget {
  final bool highlight;
  final Widget child;

  const HighlightedText({
    super.key,
    this.highlight = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: highlight ? TextStyle(
        shadows: [
          Shadow(
            color: Colors.yellow,
            offset: Offset(1, 1),
            blurRadius: 5,
          ),
        ],
      ) : null,
      child: child,
    );
  }
}