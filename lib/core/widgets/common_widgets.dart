import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'brand_widgets.dart';

class BrandCard extends StatelessWidget {
  const BrandCard(
      {super.key,
      required this.child,
      this.onTap,
      this.onLongPress,
      this.padding = const EdgeInsets.all(16),
      this.borderColor,
      this.backgroundColor,
      this.radius = BrandRadii.card,
      this.selected});
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final Radius radius;

  /// Seçim kartlarında (radyo satırları) erişilebilirlikte seçili
  /// durumu ve dokunma eylemini duyurur; null ise kart sıradan karttır.
  final bool? selected;
  @override
  Widget build(BuildContext context) {
    final card = Card(
      margin: EdgeInsets.zero,
      color: backgroundColor ??
          Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: .92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(radius),
        side: BorderSide(
            color: borderColor ??
                Theme.of(context)
                    .colorScheme
                    .outlineVariant
                    .withValues(alpha: .7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child)),
    );
    if (selected == null) return card;
    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      child: card,
    );
  }
}

/// Tek snackbar kuralı: yenisi eskisini kuyruğa atmadan değiştirir,
/// yüzen (floating) ve kapatılabilir olur; ekran değişince
/// [AppNavigationObserver] temizler. Böylece "El kaydedildi" mesajları
/// birikip alttaki düğmeyi kilitlemez.
void showBrandSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(SnackBar(
    content: Text(message),
    duration: duration,
    behavior: SnackBarBehavior.floating,
    showCloseIcon: true,
    dismissDirection: DismissDirection.horizontal,
    action: actionLabel == null
        ? null
        : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
  ));
}

/// Kaydet düğmesi neden pasif / ne eksik ipucu (sessiz pasif düğme yok).
class PanelHint extends StatelessWidget {
  const PanelHint(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        liveRegion: true,
        child: Row(children: [
          Icon(Icons.info_outline_rounded,
              size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(message,
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}

/// Çoklu seçim çubuğu (geçmiş/etiket toplu silme): seçili sayısı,
/// tümünü seç, toplu eylem ve seçimden çıkış.
class SelectionToolbar extends StatelessWidget {
  const SelectionToolbar({
    super.key,
    required this.count,
    required this.allSelected,
    required this.onSelectAll,
    required this.onCancel,
    required this.actionLabel,
    required this.onAction,
    this.actionKey,
    this.selectAllKey,
    this.busy = false,
  });

  final int count;
  final bool allSelected;
  final VoidCallback onSelectAll;
  final VoidCallback onCancel;
  final String actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final Key? selectAllKey;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Row(children: [
      IconButton(
        tooltip: l10n.commonCancel,
        icon: const Icon(Icons.close_rounded),
        onPressed: busy ? null : onCancel,
      ),
      Expanded(
        child: Text(l10n.selectionCount(count),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
      ),
      TextButton(
        key: selectAllKey,
        onPressed: busy || allSelected ? null : onSelectAll,
        child: Text(l10n.selectionSelectAll),
      ),
      FilledButton.icon(
        key: actionKey,
        style: FilledButton.styleFrom(
          backgroundColor: theme.colorScheme.error,
          foregroundColor: theme.colorScheme.onError,
        ),
        onPressed: busy || count == 0 ? null : onAction,
        icon: busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.delete_rounded, size: 18),
        label: Text(actionLabel),
      ),
    ]);
  }
}

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar(
      {super.key,
      required this.label,
      required this.colorIndex,
      this.radius = 24});
  final String label;
  final int colorIndex;
  final double radius;

  /// Android PlayerAvatar: degrade squircle + krem baş harfler.
  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final colors = avatarGradients[colorIndex % avatarGradients.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.$1, colors.$2]),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: Colors.white.withValues(alpha: .20)),
      ),
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label,
              maxLines: 1,
              style: TextStyle(
                  color: BrandColors.cream,
                  fontWeight: FontWeight.w700,
                  fontSize: (radius * 2 / 3).clamp(10, 28))),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key, required this.icon, required this.message, this.subtitle});
  final IconData icon;
  final String message;
  final String? subtitle;

  /// Android EmptyState: 88 degrade rozet, 44 altın ikon, headlineSmall
  /// başlık, bodyMedium soluk alt metin, 32 padding, ortalı.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final content = Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GradientBadge(
                    colors: const (BrandColors.deepGreen, BrandColors.green),
                    size: 88,
                    child: Icon(icon, size: 44, color: BrandColors.gold),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(subtitle!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant)),
                    ),
                ]),
          );
          // Kısa yükseklik + büyük yazıda (yatay telefon, textScale 2)
          // içerik taşmasın: ortalı ama gerekirse kaydırılabilir.
          if (!constraints.hasBoundedHeight) return content;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: content),
            ),
          );
        },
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
      return const BrandLoading();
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

  /// Android Stepper: 48dp dokunma alanlı −/+ metinleri (titleLarge),
  /// kalın değer; sınırda soluklaşmaz (değer clamp'lenir).
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget button(String glyph, int next, String label) => Semantics(
          button: true,
          label: label,
          onTap: () => onChanged(next.clamp(min, max)),
          child: ExcludeSemantics(
            child: InkWell(
              onTap: () => onChanged(next.clamp(min, max)),
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                    child: Text(glyph,
                        style: Theme.of(context).textTheme.titleLarge)),
              ),
            ),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button('−', value - 1, l10n.stepperDecrease),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            label: '$value',
            child: ExcludeSemantics(
              child: Text('$value',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        button('+', value + 1, l10n.stepperIncrease),
      ],
    );
  }
}

/// Android BrandLoading: altın spinner + "Çetele yükleniyor" metni.
class BrandLoading extends StatelessWidget {
  const BrandLoading({super.key});
  @override
  Widget build(BuildContext context) {
    final description = AppLocalizations.of(context)!.loadingContentDescription;
    final content = Column(mainAxisSize: MainAxisSize.min, children: [
      const CircularProgressIndicator(color: BrandColors.gold),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ),
    ]);
    return MergeSemantics(
      child: Semantics(
        label: description,
        liveRegion: true,
        child: ExcludeSemantics(
          // Kısa alanda (yatay + büyük yazı) yükleme sütunu taşmasın.
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (!constraints.hasBoundedHeight) return Center(child: content);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(child: content),
                ),
              );
            },
          ),
        ),
      ),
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

/// Tek seçim dili (kullanıcı testi 2027-01-01): seçili çip her yerde
/// altın, seçilmemiş çip okunaklı zemin+çerçeve; ceza çipleri eylem
/// olduğu için kırmızı kalır. Dolu hap, min 48dp, içerik genişliğinde.
enum BrandChipKind { option, player, penalty }

class BrandChip extends StatelessWidget {
  const BrandChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.kind = BrandChipKind.option,
  });

  final String label;
  final bool selected;

  /// null ise çip devre dışıdır (Android enabled=false paritesi).
  final VoidCallback? onSelected;
  final BrandChipKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onSelected != null;
    final (background, foreground, border) = switch ((kind, selected)) {
      (BrandChipKind.option, true) => (
          BrandColors.gold,
          const Color(0xFF2E1F00),
          BrandColors.gold
        ),
      (BrandChipKind.player, true) => (
          BrandColors.gold,
          const Color(0xFF2E1F00),
          BrandColors.gold
        ),
      (BrandChipKind.option, false) => (
          colors.surfaceContainerHighest,
          colors.onSurface,
          colors.outline
        ),
      (BrandChipKind.player, false) => (
          colors.surfaceContainerHighest,
          colors.onSurface,
          colors.outline
        ),
      (BrandChipKind.penalty, _) => (
          colors.errorContainer,
          colors.onErrorContainer,
          colors.errorContainer
        ),
    };
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        label: label,
        onTap: onSelected,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: enabled ? 1 : .45,
            child: Material(
              color: background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
                side: BorderSide(color: border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onSelected,
                child: ConstrainedBox(
                  // Tek rakamlı çiplerde de 48dp dokunma genişliği.
                  constraints:
                      const BoxConstraints(minHeight: 48, minWidth: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    // widthFactor: çip içerik genişliğinde kalır (Wrap'ta
                    // tam genişliğe yayılmaz), metin dikeyde ortalanır.
                    // Dar/eşit genişlikli çipte (zar sayısı, süre) etiket
                    // bölünmez; sığacak kadar ölçeklenir.
                    child: Align(
                      widthFactor: 1,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: foreground,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Android geri dairesi: surfaceContainer %85 zemin, çerçevesiz.
class BrandBackButton extends StatelessWidget {
  const BrandBackButton({super.key, this.onPressed, this.tooltip});
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surfaceContainer.withValues(alpha: .85),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
    );
  }
}

/// Ortak üst bar (Android TopAppBar paritesi): şeffaf zemin (BrandBackground
/// üstünde), serif büyük başlık, solda geri dairesi. Geri oku her ekranda
/// vardır; [onBack] verilmezse maybePop çalışır.
class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.backTooltip,
    this.actions,
  });

  final String title;
  final VoidCallback? onBack;
  final String? backTooltip;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Opak zemin: kaydırılan içerik başlık/geri düğmesinin altına
    // girip çakışmaz (kullanıcı testi 2027-01-01). Renk, BrandBackground
    // üst gradyanıyla aynıdır; ince alt çizgi ayrımı belli eder.
    return Container(
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF0A2E18)
            : const Color(0xFFEAF3E2),
        border: Border(
          bottom: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: .6)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
            child: Row(
              children: [
                BrandBackButton(onPressed: onBack, tooltip: backTooltip),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ...?actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
