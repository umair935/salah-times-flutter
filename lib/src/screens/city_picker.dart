import 'package:material_ui/material_ui.dart';

import '../data/cities.dart';

Future<City?> showCityPicker(BuildContext context, {required City selected}) {
  return showModalBottomSheet<City>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _CityPicker(selected: selected),
  );
}

class _CityPicker extends StatefulWidget {
  const _CityPicker({required this.selected});

  final City selected;

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final matches = [
      for (final c in cities)
        if (q.isEmpty || c.name.toLowerCase().contains(q) || c.province.toLowerCase().contains(q)) c,
    ];
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search city or province',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: matches.isEmpty
                ? const Center(child: Text('No city matches that search.'))
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (context, i) {
                      final c = matches[i];
                      final isSelected = c.name == widget.selected.name;
                      return ListTile(
                        title: Text(c.name),
                        subtitle: Text(c.province),
                        trailing: isSelected ? const Icon(Icons.check) : null,
                        selected: isSelected,
                        onTap: () => Navigator.of(context).pop(c),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
