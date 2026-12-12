import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/person.dart';
import '../widgets/myCard.dart';
import '../utils/columnBuilder.dart';
import './action_check_dialog.dart';
import '../provider/persons_provider.dart';

class AttributeBlock extends ConsumerWidget {
  final Person person;
  final int personIndex;
  const AttributeBlock({
    required this.person,
    required this.personIndex,
    super.key,
  });

  String _linkText(int value) {
    if (value == 0) return '-4';
    if (value == 1) return '-2';
    if (value < 4) return '-1';
    if (value < 7) return '+0';
    if (value < 10) return '+1';
    return '+2';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return myCard(
      Column(
        children: [
          const Row(
            children: [
              SizedBox(width: 40, child: Text('')),
              SizedBox(width: 40, child: Text('Value')),
              SizedBox(
                width: 30,
                child: Text('Link', textAlign: TextAlign.center),
              ),
            ],
          ),
          ColumnBuilder(
            itemCount: person.attributes.length,
            itemBuilder: (BuildContext ctxt, int index) {
              final stat = person.attributes[index];
              return Container(
                color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,
                child: InkWell(
                  onTap: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => ActionCheckDialog(
                        personIndex: personIndex,
                        attribute1: stat.statName,
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(stat.statName, textAlign: TextAlign.left),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          stat.statName == 'EDG'
                              ? '${stat.statValue} (${stat.statValue - person.condition.burnedEdge})'
                              : stat.statValue.toString(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(
                        width: stat.statName == 'EDG' ? 70 : 30,
                        child: stat.statName == 'EDG'
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Recover Edge',
                                    onPressed: person.condition.burnedEdge > 0
                                        ? () => ref
                                              .read(
                                                personsNotifierProvider
                                                    .notifier,
                                              )
                                              .recoverEdge(personIndex, 1)
                                        : null,
                                    icon: const Icon(Icons.remove, size: 16),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 24,
                                      minHeight: 24,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Burn Edge',
                                    onPressed:
                                        person.condition.burnedEdge <
                                            stat.statValue
                                        ? () => ref
                                              .read(
                                                personsNotifierProvider
                                                    .notifier,
                                              )
                                              .burnEdge(personIndex, 1)
                                        : null,
                                    icon: const Icon(Icons.add, size: 16),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 24,
                                      minHeight: 24,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                _linkText(stat.statValue),
                                textAlign: TextAlign.center,
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      'Attributes',
    );
  }
}

class AttributeBlockEdit extends StatefulWidget {
  final Person person;
  final VoidCallback onAttributeChanged;

  const AttributeBlockEdit({
    required this.person,
    required this.onAttributeChanged,
    super.key,
  });

  @override
  State<AttributeBlockEdit> createState() => _AttributeBlockEditState();
}

class _AttributeBlockEditState extends State<AttributeBlockEdit> {
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = widget.person.attributes
        .map((stat) => TextEditingController(text: stat.statValue.toString()))
        .toList();
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String _linkText(int value) {
    if (value == 0) return '-4';
    if (value == 1) return '-2';
    if (value < 4) return '-1';
    if (value < 7) return '+0';
    if (value < 10) return '+1';
    return '+2';
  }

  @override
  Widget build(BuildContext context) {
    return myCard(
      Column(
        children: [
          const Row(
            children: [
              SizedBox(width: 45, child: Text('')),
              SizedBox(width: 50, child: Text('Score')),
              SizedBox(
                width: 35,
                child: Text('Link', textAlign: TextAlign.center),
              ),
            ],
          ),
          ColumnBuilder(
            itemCount: widget.person.attributes.length,
            itemBuilder: (BuildContext ctxt, int index) {
              final stat = widget.person.attributes[index];
              return Row(
                children: [
                  SizedBox(
                    width: 45,
                    child: Text(stat.statName, textAlign: TextAlign.left),
                  ),
                  SizedBox(
                    width: 50,
                    child: TextField(
                      style: const TextStyle(fontSize: 15),
                      keyboardType: TextInputType.number,
                      controller: _controllers[index],
                      onChanged: (input) {
                        final parsed = int.tryParse(input) ?? 0;
                        setState(() {
                          stat.statValue = parsed;
                        });
                        widget.onAttributeChanged();
                      },
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 7,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 35,
                    child: Text(
                      _linkText(stat.statValue),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      'Attributes',
    );
  }
}
