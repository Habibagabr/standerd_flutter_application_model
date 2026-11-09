import 'package:flutter/material.dart';

import '../../extensions/app_themes_extension.dart';
import '../../theme/text/app_font_weights.dart';
import 'app_network_image.dart';

/// A user's round photo. Without a photo, or while it loads or fails, it
/// shows the initials of [name] on a color picked from the name (the same
/// person always gets the same color); without a name, a person icon.
///
/// ```dart
/// AppAvatar(name: user.name, imageUrl: user.photoUrl, size: 72)  // profile header
/// AppAvatar(name: 'Sara Ali')                                    // SA
/// AppAvatar(name: 'محمد أحمد')                                   // م أ
/// ```
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.name,
    this.imageUrl,
    this.size = 40,
    this.onTap,
    this.borderColor,
    this.headers,
  });

  final String? name;
  final String? imageUrl;

  /// The diameter.
  final double size;
  final VoidCallback? onTap;

  /// A ring around the photo, e.g. the card color on a cover image.
  final Color? borderColor;

  /// For private photos (e.g. an Authorization header).
  final Map<String, String>? headers;

  /// Up to two letters: the first of the first and last words.
  /// `Sara Ali` → `SA`, `sara` → `S`, `  ` → ``.
  static String initialsOf(String? name) {
    final List<String> words = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    // characters: one letter even for emoji and combined letters.
    String first(String word) => word.characters.first.toUpperCase();
    return words.length == 1
        ? first(words.first)
        : first(words.first) + first(words.last);
  }

  /// A stable color for [name]: the same name always gives the same one,
  /// dark enough for white text.
  static Color colorFor(String? name) {
    final String key = (name ?? '').trim().toLowerCase();
    var hash = 0;
    for (final int unit in key.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return HSLColor.fromAHSL(1, (hash % 360).toDouble(), 0.45, 0.42).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final String initials = initialsOf(name);
    final Widget fallback = initials.isEmpty
        ? ColoredBox(
            color: context.appColors.tileColor,
            child: Icon(
              Icons.person_outline,
              size: size * 0.55,
              color: context.appColors.textSecondary,
            ),
          )
        : ColoredBox(
            color: colorFor(name),
            child: Center(
              child: Text(
                initials,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.38,
                  fontWeight: AppFontWeights.semiBold,
                  height: 1,
                ),
              ),
            ),
          );

    Widget avatar = SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: imageUrl == null || imageUrl!.trim().isEmpty
            ? fallback
            : AppNetworkImage(
                imageUrl,
                width: size,
                height: size,
                headers: headers,
                placeholder: fallback,
                errorWidget: fallback,
              ),
      ),
    );

    if (borderColor != null) {
      avatar = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor!, width: 2),
        ),
        child: avatar,
      );
    }
    if (onTap != null) {
      avatar = InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: avatar,
      );
    }
    return Semantics(label: name, image: true, child: avatar);
  }
}
