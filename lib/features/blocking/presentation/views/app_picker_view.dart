import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/page_kit.dart';
import '../viewmodels/app_blocker_notifier.dart';

/// Names for package names. Popular apps are known also when they are not installed.
final appNamesProvider = Provider<Map<String, String>>((ref) => {
      for (final app in kPopularBlockableApps) app.pkg: app.name,
      for (final app in ref.watch(installedAppsProvider).value ?? const <({String name, String pkg})>[])
        app.pkg: app.name,
    });

/// Lets the person tick apps. Returns the ticked ones, or null when it was left.
Future<Set<String>?> pickApps(BuildContext context, {required String title, required Set<String> chosen}) =>
    Navigator.push<Set<String>>(
      context,
      MaterialPageRoute(builder: (_) => AppPickerView(title: title, chosen: chosen)),
    );

class AppPickerView extends ConsumerStatefulWidget {
  const AppPickerView({super.key, required this.title, required this.chosen});

  final String title;
  final Set<String> chosen;

  @override
  ConsumerState<AppPickerView> createState() => _AppPickerViewState();
}

class _AppPickerViewState extends ConsumerState<AppPickerView> {
  late final _chosen = {...widget.chosen};
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final names = ref.watch(appNamesProvider);
    final apps = {...names.keys, ..._chosen}
        .map((pkg) => (pkg: pkg, name: names[pkg] ?? pkg))
        .where((app) => app.name.toLowerCase().contains(_search.toLowerCase()))
        .toList()
      ..sort((a, b) {
        final first = widget.chosen.contains(a.pkg), second = widget.chosen.contains(b.pkg);
        return first == second ? a.name.toLowerCase().compareTo(b.name.toLowerCase()) : (first ? -1 : 1);
      });
    return SubPage(
      title: widget.title,
      bottom: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: () => Navigator.pop(context, _chosen),
          child: Text(_chosen.isEmpty ? 'Save without apps' : 'Save ${_chosen.length} ${_chosen.length == 1 ? 'app' : 'apps'}'),
        ),
      ),
      children: [
        TextField(
          onChanged: (value) => setState(() => _search = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Search'),
        ),
        PanelGroup(children: [
          for (final app in apps)
            SettingLink(
              icon: Icons.apps_rounded,
              title: app.name,
              onTap: () => _toggle(app.pkg),
              trailing: Checkbox(value: _chosen.contains(app.pkg), onChanged: (_) => _toggle(app.pkg)),
            ),
          if (apps.isEmpty) const Text('No app has this name.'),
        ]),
      ],
    );
  }

  void _toggle(String pkg) => setState(() => _chosen.contains(pkg) ? _chosen.remove(pkg) : _chosen.add(pkg));
}
