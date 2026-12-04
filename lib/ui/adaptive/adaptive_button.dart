import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/utils/platform_utils.dart';

enum AdaptiveButtonType {
  isNull,
  normal,
  outlined,
  destructive,
  destructiveContainer,
  primary,
  secondary,
  tertiary,
  primaryContainer,
  secondaryContainer,
  tertiaryContainer
}

class AdaptiveButton {
  static CupertinoButtonSize get large => CupertinoButtonSize.large;
  static CupertinoButtonSize get medium => CupertinoButtonSize.medium;
  static CupertinoButtonSize get small => CupertinoButtonSize.small;

  // ------------------------------------------------------------
  // MATERIAL
  // ------------------------------------------------------------
  static Widget _materialButton({
    required BuildContext context,
    required VoidCallback? onPressed,
    Widget? child,
    IconData? icon,
    Widget? iconWidget,
    AdaptiveButtonType type = AdaptiveButtonType.normal,
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    double? elevation,
    BorderRadius? borderRadius,
  }) {

    final effectiveRadius = borderRadius ?? BorderRadius.circular(6);
    final shape = RoundedRectangleBorder(borderRadius: effectiveRadius);

    final bool isOutlined = type == AdaptiveButtonType.outlined;
    // Use FilledButton when a background color is explicitly requested so the
    // color is always fully visible (M3 ElevatedButton surface-tints instead).
    final bool useFilled = !isOutlined && backgroundColor != null;

    final ButtonStyle style;
    if (isOutlined) {
      style = OutlinedButton.styleFrom(
        foregroundColor: foregroundColor,
        padding: padding,
        minimumSize: minimumSize,
        shape: shape,
        side: foregroundColor != null ? BorderSide(color: foregroundColor) : null,
      );
    } else if (useFilled) {
      style = FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: padding,
        minimumSize: minimumSize,
        shape: shape,
      );
    } else {
      style = ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: padding,
        minimumSize: minimumSize,
        elevation: elevation,
        shape: shape,
      );
    }

    final Widget? effectiveIcon = iconWidget ?? (icon != null ? Icon(icon) : null);

    if (effectiveIcon != null) {
      if (child == null) {
        return IconButton(
          icon: effectiveIcon,
          style: style,
          onPressed: onPressed,
        );
      }

      if (isOutlined) {
        return OutlinedButton.icon(
          onPressed: onPressed,
          icon: effectiveIcon,
          label: child,
          style: style,
        );
      }

      if (useFilled) {
        return FilledButton.icon(
          onPressed: onPressed,
          icon: effectiveIcon,
          label: child,
          style: style,
        );
      }

      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: effectiveIcon,
        label: child,
        style: style,
      );
    }

    if (isOutlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: child,
      );
    }

    if (useFilled) {
      return FilledButton(
        onPressed: onPressed,
        style: style,
        child: child,
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
  }

  // ------------------------------------------------------------
  // CUPERTINO
  // ------------------------------------------------------------
  /// iOS: the package's button on its solid surface (no glass shader), as
  /// [GlassPrimaryButton]: a flat fill in the type's colour, to the sizes of
  /// the Cupertino button it replaces. The package's solid button has no
  /// outline, so [AdaptiveButtonType.outlined] draws its border around a
  /// transparent one.
  static Widget _cupertinoButton({
    required BuildContext context,
    required VoidCallback? onPressed,
    Widget? child,
    IconData? icon,
    Widget? iconWidget,
    AdaptiveButtonType type = AdaptiveButtonType.normal,
    Color? foregroundColor,
    Color? backgroundColor,
    EdgeInsetsGeometry? padding,
    BorderRadius? borderRadius,
    CupertinoButtonSize? size,
  }) {
    final sizeStyle = size ?? CupertinoButtonSize.medium;
    final theme = CupertinoTheme.of(context);
    final bool isDisabled = onPressed == null;
    final bool isOutlined = type == AdaptiveButtonType.outlined;

    final Color effectiveFg = isDisabled
        ? CupertinoColors.secondaryLabel.resolveFrom(context)
        : foregroundColor ??
              (isOutlined ? theme.primaryColor : theme.primaryContrastingColor);
    // Disabled: the grey fill of a disabled Cupertino button.
    final Color? fill = isDisabled
        ? CupertinoColors.quaternarySystemFill.resolveFrom(context)
        : isOutlined
        ? null
        : backgroundColor ?? theme.primaryColor;

    // The text styles of a Cupertino button, in the app's font.
    final TextStyle textStyle =
        (sizeStyle == CupertinoButtonSize.small
                ? theme.textTheme.actionSmallTextStyle
                : theme.textTheme.actionTextStyle)
            .copyWith(color: effectiveFg);

    // Pick an explicit icon size so it never shrinks
    final double iconPx = sizeStyle == CupertinoButtonSize.large ? 24.0 : 20.0;

    // Measure typical text height from current theme (no arbitrary height)
    final double textHeight = _measureCupertinoTextHeight(
      context,
      theme.textTheme.textStyle,
    );

    // Ensure icon-only has at least the same content height as text buttons
    final double targetContentHeight = math.max(iconPx, textHeight);

    Widget buildIcon() { // This is done to keep the same height for icon only button
      if(child != null) {
        return Icon(
            icon,
            color: effectiveFg,
            size: size == CupertinoButtonSize.large ? 24 : null,
          );
      }

      return SizedBox(
        height: targetContentHeight,
        child: Center(
          child: Icon(icon, color: effectiveFg, size: iconPx),
        ),
      );
    }

    Widget content = child ?? const SizedBox.shrink();
    if (icon != null || iconWidget != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget ?? buildIcon(),
          if (child != null) ...[
            const SizedBox(width: 8),
            Flexible(child: child),
          ]
        ],
      );
    }

    final radius = borderRadius ?? BorderRadius.circular(8);
    final minSize = kCupertinoButtonMinSize[sizeStyle]!;
    Widget button = lg.GlassButton.custom(
      onTap: onPressed ?? () {},
      shape: lg.LiquidRoundedSuperellipse(borderRadius: radius.topLeft.x),
      surfaceStyle: lg.GlassSurfaceStyle.solid,
      style: fill == null
          ? lg.GlassButtonStyle.transparent
          : lg.GlassButtonStyle.prominent,
      color: fill,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
        child: Padding(
          padding: padding ?? kCupertinoButtonPadding[sizeStyle]!,
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: DefaultTextStyle(
              style: textStyle,
              child: IconTheme(
                data: IconThemeData(
                  color: effectiveFg,
                  size: (textStyle.fontSize ?? 17) * 1.2,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );

    if (isOutlined) {
      button = DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            borderRadius: radius,
            side: BorderSide(color: effectiveFg),
          ),
        ),
        child: button,
      );
    }
    // Disabled: inert, and drawn as it is (the package would dim it).
    if (isDisabled) {
      button = Semantics(
        enabled: false,
        child: IgnorePointer(child: ExcludeFocus(child: button)),
      );
    }
    return button;
  }

  static double _measureCupertinoTextHeight(BuildContext context, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: 'Ag', style: style), // 'Ag' covers ascender/descender
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    return tp.height;
  }

  static Color? _bgColorHelper(Color? user, AdaptiveButtonType type, BuildContext context) {
    Color? bgColor;
    if (user != null) {
      bgColor = user;
    } else {
      switch (type) {
        case AdaptiveButtonType.outlined:
          bgColor = Colors.transparent;
          break;
        case AdaptiveButtonType.destructive:
          bgColor = AdaptiveThemeColor.error(context);
          break;
        case AdaptiveButtonType.destructiveContainer:
          bgColor = AdaptiveThemeColor.errorContainer(context);
          break;
        case AdaptiveButtonType.primary:
          bgColor = AdaptiveThemeColor.primary(context);
          break;
        case AdaptiveButtonType.secondary:
          bgColor = AdaptiveThemeColor.secondary(context);
          break;
        case AdaptiveButtonType.tertiary:
          bgColor = AdaptiveThemeColor.tertiary(context);
          break;
        case AdaptiveButtonType.primaryContainer:
          bgColor = AdaptiveThemeColor.primaryContainer(context);
          break;
        case AdaptiveButtonType.secondaryContainer:
          bgColor = AdaptiveThemeColor.secondaryContainer(context);
          break;
        case AdaptiveButtonType.tertiaryContainer:
          bgColor = AdaptiveThemeColor.tertiaryContainer(context);
          break;
        case AdaptiveButtonType.normal:
          bgColor = AdaptiveThemeColor.normal(context);
          break;
        default:
          bgColor = null;
      }
    }

    return bgColor;
  }

  static Color? _fgColorHelper(Color? user, AdaptiveButtonType type, BuildContext context) {
    Color? fgColor;
    if (user != null) {
      fgColor = user;
    } else {
      switch (type) {
        case AdaptiveButtonType.outlined:
          fgColor = AdaptiveThemeColor.primary(context);
          break;
        case AdaptiveButtonType.destructive:
          fgColor = AdaptiveThemeColor.onError(context);
          break;
        case AdaptiveButtonType.destructiveContainer:
          fgColor = AdaptiveThemeColor.onErrorContainer(context);
          break;
        case AdaptiveButtonType.primary:
          fgColor = AdaptiveThemeColor.onPrimary(context);
          break;
        case AdaptiveButtonType.secondary:
          fgColor = AdaptiveThemeColor.onSecondary(context);
          break;
        case AdaptiveButtonType.tertiary:
          fgColor = AdaptiveThemeColor.onTertiary(context);
          break;
        case AdaptiveButtonType.primaryContainer:
          fgColor = AdaptiveThemeColor.onPrimaryContainer(context);
          break;
        case AdaptiveButtonType.secondaryContainer:
          fgColor = AdaptiveThemeColor.onSecondaryContainer(context);
          break;
        case AdaptiveButtonType.tertiaryContainer:
          fgColor = AdaptiveThemeColor.onTertiaryContainer(context);
          break;
        case AdaptiveButtonType.normal:
          fgColor = AdaptiveThemeColor.onNormal(context);
          break;
        default:
          fgColor = null;
      }
    }

    return fgColor;
  }

  // ------------------------------------------------------------
  // PUBLIC API
  // ------------------------------------------------------------
  static Widget build({
    required BuildContext context,
    required VoidCallback? onPressed,
    Widget? label,
    IconData? icon,
    Widget? iconWidget,
    AdaptiveButtonType type = AdaptiveButtonType.normal,
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    CupertinoButtonSize? size,
    double? elevation,
    BorderRadius? borderRadius,
  }) {
    if(label == null && icon == null && iconWidget == null) throw ArgumentError("Icon and label cannot be null together");

    if (AppPlatform.isApple) {
      return _cupertinoButton(
        context: context,
        child: label,
        onPressed: onPressed,
        icon: icon,
        iconWidget: iconWidget,
        type: type,
        backgroundColor: _bgColorHelper(backgroundColor, type, context),
        foregroundColor: _fgColorHelper(foregroundColor, type, context),
        padding: padding,
        borderRadius: borderRadius,
        size: size,
      );
    } else {
      return _materialButton(
        context: context,
        child: label,
        onPressed: onPressed,
        icon: icon,
        iconWidget: iconWidget,
        type: type,
        backgroundColor: _bgColorHelper(backgroundColor, type, context),
        foregroundColor: _fgColorHelper(foregroundColor, type, context),
        padding: padding,
        minimumSize: minimumSize,
        elevation: elevation,
        borderRadius: borderRadius,
      );
    }
  }
}
