import 'package:material_ui/material_ui.dart';

class SelectSize extends StatefulWidget {
  const SelectSize({super.key, required this.onChanged, required this.size});

  final Function onChanged;
  final String size;

  @override
  State<SelectSize> createState() => _SelectSizeState();
}

class _SelectSizeState extends State<SelectSize> {
  late String _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.size;
  }

  @override
  void didUpdateWidget(covariant SelectSize oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.size != widget.size) {
      _selectedSize = widget.size;
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> size = [
      'Monstrous',
      'VeryLarge',
      'Large',
      'Medium',
      'Small',
      'VerySmall',
      'ExtremelySmall',
      'Tiny',
    ];
    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        labelText: 'Size',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: _selectedSize,
      focusColor: Colors.white,
      items: size.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 15.0)),
        );
      }).toList(),
      onChanged: (v) {
        setState(() {
          _selectedSize = v!;
          widget.onChanged(v);
        });
      },
    );
  }
}
