import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Hides the keyboard by clearing the focused field, if any.
void dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

/// Content for a `Scaffold.bottomNavigationBar` that holds a screen's main
/// action (Continue, Analyze, Generate…).
///
/// The Scaffold lays its bottom bar out at the bottom of the screen, under the
/// keyboard, so a plain footer there is covered while the user types. This
/// lifts [child] above the keyboard (the body shrinks to match, because the
/// Scaffold sizes the body to clear the taller bar) and adds a "Done" bar so
/// the keyboard can always be closed — multi-line fields and the phone pad
/// have no return key that does it.
///
/// Keeping the footer in the bottom bar (rather than the body) still lays
/// snackbars out above the button instead of covering it.
class KeyboardAwareFooter extends StatelessWidget {
  const KeyboardAwareFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOpen = keyboard > 0;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        // A min-size Column: the slot's loose constraints would otherwise
        // stretch the footer to the full screen height.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [child, if (keyboardOpen) const KeyboardDoneBar()],
        ),
      ),
    );
  }
}

/// A slim bar with a "Done" button that closes the keyboard, shown on top of
/// it like the iOS input accessory bar.
class KeyboardDoneBar extends StatelessWidget {
  const KeyboardDoneBar({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          child: TextButton(
            onPressed: dismissKeyboard,
            child: const Text(AppStrings.keyboardDone),
          ),
        ),
      ),
    );
  }
}
