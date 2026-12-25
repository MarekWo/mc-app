import 'package:material_ui/material_ui.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import 'contacts_page.dart';

/// The filter button of the contacts list and the map: an icon in the app
/// bar (marked while a filter is on) that opens [showContactFilter].
class ContactFilterButton extends StatelessWidget {
  const ContactFilterButton({super.key, required this.filter, required this.onChanged, this.radio = false});
  final ContactFilter filter;
  final ValueChanged<ContactFilter> onChanged;

  /// Of a radio of the phone's own, not of a server.
  final bool radio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.filterTitle,
      icon: Badge(
        isLabelVisible: filter.active,
        smallSize: 8,
        child: Icon(filter.active ? Icons.filter_alt : Icons.filter_alt_outlined),
      ),
      onPressed: () => showContactFilter(context, filter, onChanged, radio: radio),
    );
  }
}

/// Type, favourites and where a contact is stored, in a bottom sheet;
/// every change applies at once.
Future<void> showContactFilter(
    BuildContext context, ContactFilter initial, ValueChanged<ContactFilter> onChanged,
    {bool radio = false}) {
  var f = initial;
  return showModalBottomSheet<void>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, set) {
      final l10n = AppLocalizations.of(c);
      void apply(ContactFilter n) {
        set(() => f = n);
        onChanged(n);
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(l10n.filterTitle, style: Theme.of(c).textTheme.titleLarge)),
              TextButton(
                onPressed: f.active ? () => apply(ContactFilter(query: f.query)) : null,
                child: Text(l10n.filterClear),
              ),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.star),
              title: Text(l10n.filterFavourites),
              value: f.favouritesOnly,
              onChanged: (v) => apply(f.copyWith(favouritesOnly: v)),
            ),
            const SizedBox(height: 4),
            Text(l10n.contactType, style: Theme.of(c).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [
              ChoiceChip(
                label: Text(l10n.filterAllTypes),
                selected: f.type == null,
                onSelected: (_) => apply(f.copyWith(clearType: true)),
              ),
              for (final t in const [NodeType.chat, NodeType.repeater, NodeType.room, NodeType.sensor])
                ChoiceChip(
                  avatar: Icon(nodeIcon(t), size: 18),
                  label: Text(nodeTypeLabel(l10n, t)),
                  selected: f.type == t,
                  onSelected: (_) => apply(f.copyWith(type: t)),
                ),
            ]),
            const SizedBox(height: 12),
            Text(l10n.storedWhere, style: Theme.of(c).textTheme.labelLarge),
            const SizedBox(height: 6),
            SegmentedButton<ContactPlace>(
              segments: [
                ButtonSegment(value: ContactPlace.all, label: Text(l10n.filterAllPlaces)),
                ButtonSegment(value: ContactPlace.radio, label: Text(l10n.filterOnRadio)),
                ButtonSegment(value: ContactPlace.cache, label: Text(radio ? l10n.filterPhone : l10n.filterCache)),
              ],
              selected: {f.place},
              onSelectionChanged: (v) => apply(f.copyWith(place: v.first)),
            ),
          ]),
        ),
      );
    }),
  );
}
