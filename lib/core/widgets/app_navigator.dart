import 'package:material_ui/material_ui.dart';

class AppNavigationObserver extends NavigatorObserver {
  final List<String> _stack = [];
  bool contains(String name) => _stack.contains(name);

  /// Sayfa değişince snackbar temizlenir: "El kaydedildi" mesajı
  /// sonraki ekranın düğmesini kapatmaz. Diyaloglar (PopupRoute)
  /// temizlemez; diyalog kapanınca gösterilen mesaj yaşar.
  void _clearSnackBars(Route<dynamic> route) {
    if (route is! PageRoute) return;
    final context = navigator?.context;
    if (context == null) return;
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Yeni Navigator (uygulama/test yeniden başlatma): eski yığın geçersiz.
    if (previousRoute == null) {
      _stack.clear();
    } else {
      _clearSnackBars(route);
    }
    final name = route.settings.name;
    if (name != null) _stack.add(name);
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _clearSnackBars(route);
    final name = route.settings.name;
    if (name != null) _stack.remove(name);
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _clearSnackBars(route);
    final name = route.settings.name;
    if (name != null) _stack.remove(name);
    super.didRemove(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) _clearSnackBars(newRoute);
    final oldName = oldRoute?.settings.name;
    if (oldName != null) _stack.remove(oldName);
    final newName = newRoute?.settings.name;
    if (newName != null) _stack.add(newName);
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}

final appNavigationObserver = AppNavigationObserver();

class AppNavigator {
  AppNavigator._();
  static Future<T?> pushUnique<T extends Object?>(
      BuildContext context, String name, WidgetBuilder builder) {
    if (appNavigationObserver.contains(name)) return Future<T?>.value(null);
    return Navigator.of(context).push<T>(MaterialPageRoute<T>(
        settings: RouteSettings(name: name), builder: builder));
  }
}
