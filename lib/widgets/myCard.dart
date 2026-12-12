import 'package:material_ui/material_ui.dart';

Widget myCard(Widget mainbody, String title) {
  return Stack(
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 0.0, top: 10, bottom: 7, right: 5),
        child: Card(
          shape: BeveledRectangleBorder(
            //<-- 2. SEE HERE
            side: const BorderSide(color: Colors.black87, width: 1),
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              top: 25,
              bottom: 7,
              right: 15,
            ),
            child: mainbody,
          ),
        ),
      ),
      Card(
        color: Colors.black,
        shape: BeveledRectangleBorder(
          //<-- 2. SEE HERE
          side: const BorderSide(color: Colors.black87, width: 1),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 20.0,
            top: 7,
            bottom: 7,
            right: 20,
          ),
          child: Text(title, style: const TextStyle(color: Colors.white)),
        ),
      ),
    ],
  );
}

Widget myLowCard(Widget mainbody, String title) {
  return Stack(
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 0.0, top: 10, bottom: 7, right: 5),
        child: Card(
          shape: BeveledRectangleBorder(
            //<-- 2. SEE HERE
            side: const BorderSide(color: Colors.black87, width: 1),
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              top: 10,
              bottom: 7,
              right: 15,
            ),
            child: mainbody,
          ),
        ),
      ),
      Card(
        color: Colors.black,
        shape: BeveledRectangleBorder(
          //<-- 2. SEE HERE
          side: const BorderSide(color: Colors.black87, width: 1),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 20.0,
            top: 7,
            bottom: 7,
            right: 20,
          ),
          child: Text(title, style: const TextStyle(color: Colors.white)),
        ),
      ),
    ],
  );
}

Widget myOutlineCard(Widget mainbody) {
  return Stack(
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 0.0, top: 10, bottom: 7, right: 5),
        child: Card(
          shape: BeveledRectangleBorder(
            //<-- 2. SEE HERE
            side: const BorderSide(color: Colors.black87, width: 1),
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              top: 5,
              bottom: 10,
              right: 20,
            ),
            child: mainbody,
          ),
        ),
      ),
    ],
  );
}
