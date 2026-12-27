import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/brand_background.dart';
import 'brand_widgets.dart';

class BrandCard extends StatelessWidget {
  const BrandCard(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Card(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainer
            .withValues(alpha: .92),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(BrandRadii.card),
          side: BorderSide(
              color: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: .7)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar(
      {super.key,
      required this.label,
      required this.colorIndex,
      this.radius = 22});
  final String label;
  final int colorIndex;
  final double radius;

  /// Android PlayerAvatar: degrade squircle + krem baş harfler.
  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final colors =
        avatarGradients[colorIndex % avatarGradients.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.$1, colors.$2]),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: Colors.white.withValues(alpha: .20)),
      ),
      child: Text(label,
          style: TextStyle(
              color: BrandColors.cream,
              fontWeight: FontWeight.w700,
              fontSize: radius * .72)),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 42, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge),
        ]),
      );
}

class AsyncContent<T> extends StatelessWidget {
  const AsyncContent(
      {super.key,
      required this.value,
      required this.onRetry,
      required this.builder,
      required this.errorText,
      required this.retryText});
  final AsyncSnapshot<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;
  final String errorText;
  final String retryText;
  @override
  Widget build(BuildContext context) {
    if (value.connectionState == ConnectionState.waiting && !value.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    if (value.hasError || !value.hasData) {
      return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(errorText),
        TextButton(onPressed: onRetry, child: Text(retryText))
      ]));
    }
    return builder(value.data as T);
  }
}

class DoubleTapGuard {
  bool _busy = false;
  bool get isBusy => _busy;
  Future<void> run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }
}

/// Compact +/- stepper used by the game entry panels.
class IntStepper extends StatelessWidget {
  const IntStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget button(IconData icon, bool enabled, VoidCallback onTap) => InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 30,
            height: 32,
            child: Icon(
              icon,
              size: 20,
              color: enabled
                  ? colors.onSurface
                  : colors.onSurface.withValues(alpha: .38),
            ),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.remove, value > min, () => onChanged(value - 1)),
        SizedBox(
            width: 28,
            child: FittedBox(
                fit: BoxFit.scaleDown, child: Text('$value'))),
        button(Icons.add, value < max, () => onChanged(value + 1)),
      ],
    );
  }
}

enum FormPhase { idle, validating, submitting, failed }

@immutable
class FormStatus {
  const FormStatus(this.phase, {this.message});
  const FormStatus.idle() : this(FormPhase.idle);
  final FormPhase phase;
  final String? message;
  bool get busy =>
      phase == FormPhase.validating || phase == FormPhase.submitting;
}

class AppPage extends StatelessWidget {
  const AppPage(
      {super.key,
      required this.title,
      required this.child,
      this.floatingActionButton});
  final String title;
  final Widget child;
  final Widget? floatingActionButton;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        floatingActionButton: floatingActionButton,
        body: BrandBackground(child: SafeArea(child: child)),
      );
}
