// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:time_of_war/utils/columnBuilder.dart';

import '../models/traits.dart';
import 'myCard.dart';

class TraitsList extends ConsumerWidget {
  List<Trait> traits;
  int personIndex;

  TraitsList({Key? key, required this.traits, required this.personIndex})
      : super(key: key);

  Widget showTrait(index) {
    String text;
    (traits[index].traitValue != null)
        ? {
            (traits[index].traitDesc == null || traits[index].traitDesc == '')
                ? {
                    text =
                        '${traits[index].traitName} (${traits[index].traitValue})'
                  }
                : {
                    text =
                        '${traits[index].traitName} (${traits[index].traitValue}), ${traits[index].traitDesc}'
                  }
          }
        : text = traits[index].traitName;
    return Text(text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return myCard(
      ColumnBuilder(
        itemCount: traits.length,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        itemBuilder: (BuildContext ctxt, int index) {
          return 
              Row(mainAxisSize: MainAxisSize.min,
                children: [
                  Container(   width: 250,           color: (index % 2 == 0) ? Colors.grey[200] : Colors.white, key: ValueKey(index),
              child: showTrait(index)),
                ],
              );},
            
          
        
      ),
      'Traits',
    );
  }
}

class TraitsListEdit extends ConsumerStatefulWidget {
  List<Trait> traits;
  int personIndex;
  final Function onTraitChanged;

  TraitsListEdit({
    Key? key,
    required this.traits,
    required this.personIndex,
    required this.onTraitChanged,
  }) : super(key: key);

  @override
  ConsumerState<TraitsListEdit> createState() => TraitsListEditState();
}

class TraitsListEditState extends ConsumerState<TraitsListEdit> {
  void remove(int index) => setState(() {
        widget.traits.removeAt(index);
        widget.onTraitChanged(widget.traits);
      });

  Widget traitTile(
      {required List<Trait> trait,
      required int index,
      required BuildContext context}) {
    String text;
    (widget.traits[index].traitValue != null)
        ? {
            (widget.traits[index].traitDesc == null ||
                    widget.traits[index].traitDesc == '')
                ? {
                    text =
                        '${widget.traits[index].traitName} (${widget.traits[index].traitValue})'
                  }
                : {
                    text =
                        '${widget.traits[index].traitName} (${widget.traits[index].traitValue}), ${widget.traits[index].traitDesc}'
                  }
          }
        : text = widget.traits[index].traitName;
    return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
      child: Row(
        key: ValueKey(index),
        children: <Widget>[
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.18,
            child: Text(text),
          ),
          IconButton(
            constraints: const BoxConstraints(),
            iconSize: 20,
            hoverColor: Colors.amberAccent,
            splashRadius: 20.0,
            padding: EdgeInsets.zero,
            visualDensity: const VisualDensity(horizontal: 0.0, vertical: -4.0),
            icon: const Icon(
              Icons.delete,
              color: Colors.black,
            ),
            onPressed: () => remove(index),
          ), //;
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //final persons = Provider.of<Persons>(context);
//    var person = ref.watch(personsNotifierProvider)[personIndex];
    return Stack(
      children: [
        Padding(
          padding:
              const EdgeInsets.only(left: 0.0, top: 10, bottom: 7, right: 5),
          child: Card(
            shape: BeveledRectangleBorder(
              //<-- 2. SEE HERE
              side: const BorderSide(
                color: Colors.black87,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Padding(
                padding: const EdgeInsets.only(
                    left: 20.0, top: 20, bottom: 7, right: 5),
                child: SizedBox(
                  width: 300,
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = widget.traits.removeAt(oldIndex);
                        widget.traits.insert(newIndex, item);
                      });
                    },
                    itemCount: widget.traits.length,
                    itemBuilder: (BuildContext ctxt, int index) {
                      return traitTile(
                          trait: widget.traits, index: index, context: context);
                    },
                  ),
                )),
          ),
        ),
        Card(
          color: Colors.black,
          shape: BeveledRectangleBorder(
            //<-- 2. SEE HERE
            side: const BorderSide(
              color: Colors.black87,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: const Padding(
            padding: EdgeInsets.only(left: 20.0, top: 7, bottom: 7, right: 20),
            child: Text(
              'Traits',
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
