import 'package:material_ui/material_ui.dart';

import '../provider/persons_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

//TODO: Aanpassen kleur van de dropdown

class SelectChar extends ConsumerStatefulWidget {
  const SelectChar({super.key, required this.onChanged, this.index});

  final Function onChanged;
  final int? index;

  @override
  ConsumerState<SelectChar> createState() => _SelectCharState();
}

class _SelectCharState extends ConsumerState<SelectChar> {
  String? selectedChar;

  @override
  Widget build(BuildContext context) {
    var persons = ref.watch(personsNotifierProvider);
    if (widget.index != null) {
      selectedChar = persons[widget.index!].name;
    }

    final Map<String, String> dataset = {};
    int i = 0;
    while (persons.length > i) {
      dataset[persons[i].name!] = persons[i].id;
      i++;
    }

    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        labelText: 'Character',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: selectedChar,
      focusColor: Colors.white,
      items: dataset.keys.map((String value) {
        return DropdownMenuItem(value: value, child: Text(value));
      }).toList(),
      onChanged: (v) {
        setState(() {
          selectedChar = v;
          int attackerIndex = persons.indexWhere(
            (element) => element.id == dataset[v],
          );
          widget.onChanged(attackerIndex);
        });
      },
    );
  }
}
