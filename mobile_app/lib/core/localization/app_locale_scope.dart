import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/widgets.dart';

/// Keeps [L10n.current] in sync with the active app locale and refreshes the
/// subtree after a language change, without recreating any state (routes,
/// forms and providers are preserved).
class AppLocaleScope extends StatefulWidget {
  const AppLocaleScope({required this.child, super.key});

  final Widget child;

  @override
  State<AppLocaleScope> createState() => _AppLocaleScopeState();
}

class _AppLocaleScopeState extends State<AppLocaleScope> {
  String? _localeName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final AppLocalizations localizations = context.l10n;
    L10n.update(localizations);

    final String? previousLocaleName = _localeName;
    _localeName = localizations.localeName;

    if (previousLocaleName != null &&
        previousLocaleName != localizations.localeName) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _rebuildDescendants(context as Element);
        }
      });
    }
  }

  void _rebuildDescendants(Element root) {
    void markNeedsBuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(markNeedsBuild);
    }

    root.visitChildren(markNeedsBuild);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
