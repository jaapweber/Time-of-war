// Toevoegen stun & unconscious toggles

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/columnBuilder.dart';
import '../provider/persons_provider.dart';

class Fatigue extends ConsumerWidget {
  final int personIndex;
  const Fatigue({
    required this.personIndex,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var person = ref.watch(personsNotifierProvider)[personIndex];
    var wilIndex =
        person.attributes.indexWhere((element) => element.statName == "WIL");
    int fatigue;
    int max = person.attributes[wilIndex].statValue * 2;
    (person.condition.fatigue != null
        ? fatigue = person.condition.fatigue: fatigue = 0);

    if (fatigue == 0) {
      return Row(
        children: [
          RowBuilder(
              itemCount: person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: max - person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              })
        ],
      );
    }
//Als fat <= WIL
//Rood, grijs, break, grijs
    else if (fatigue <= person.attributes[wilIndex].statValue) {
      return Row(
        children: [
          RowBuilder(
              itemCount: fatigue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          RowBuilder(
              itemCount: person.attributes[wilIndex].statValue - fatigue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: max - person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              })
        ],
      );
    }

//Als fat > wil
//Rood, break, rood, grijs
    else if (fatigue > person.attributes[wilIndex].statValue && fatigue < max) {
      return Row(
        children: [
          RowBuilder(
              itemCount: person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: fatigue - person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          RowBuilder(
              itemCount: max - fatigue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              })
        ],
      );
    }

//Als fat >= max
//Rood, break, rood

    else {
      return Row(
        children: [
          RowBuilder(
              itemCount: person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: max - person.attributes[wilIndex].statValue,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              })
        ],
      );
    }
  }
}

class Health extends ConsumerWidget {
  final int personIndex;
  const Health({
    required this.personIndex,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var person = ref.watch(personsNotifierProvider)[personIndex];
    var bodIndex =
        person.attributes.indexWhere((element) => element.statName == "BOD");
    int damage;
    (person.condition.damageReceived != null)
        ? (person.condition.damageReceived>= 0)
            ? damage = person.condition.damageReceived: damage = 0
        : damage = 0;
 
    int hitPoints = person.attributes[bodIndex].statValue*2;
    int mark25 = (hitPoints / 4).ceil();
    int mark50 = (hitPoints / 2).ceil();
    int mark75 = (hitPoints / 4 * 3).ceil();
    int mark100 = hitPoints;

    if (damage == 0) {
      return Row(
        children: [
          RowBuilder(
              itemCount: mark25,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: mark50 - mark25,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: mark75 - mark50,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              }),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.white),
              shape: BoxShape.rectangle,
            ),
            height: 14.0,
            width: 5.0,
          ),
          RowBuilder(
              itemCount: mark100 - mark75,
              itemBuilder: (BuildContext ctxt, int index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    border: Border.all(color: Colors.black),
                    shape: BoxShape.circle,
                  ),
                  height: 10.0,
                  width: 10.0,
                );
              })
        ],
      );
    } else if (damage <= mark25) {
      {
        return Row(
          children: [
            RowBuilder(
                itemCount: damage,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            RowBuilder(
                itemCount: mark25 - damage,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark50 - mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark75 - mark50,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark100 - mark75,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                })
          ],
        );
      }
    } else if (damage <= mark50) {
      {
        return Row(
          children: [
            RowBuilder(
                itemCount: mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: damage - mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            RowBuilder(
                itemCount: mark50 - damage,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark75 - mark50,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark100 - mark75,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                })
          ],
        );
      }
    } else if (damage <= mark75) {
      {
        return Row(
          children: [
            RowBuilder(
                itemCount: mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark50 - mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: damage - mark50,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            RowBuilder(
                itemCount: mark75 - damage,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark100 - mark75,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                })
          ],
        );
      }
    } else if (damage < mark100) {
      {
        return Row(
          children: [
            RowBuilder(
                itemCount: mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark50 - mark25,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: mark75 - mark50,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
                shape: BoxShape.rectangle,
              ),
              height: 14.0,
              width: 5.0,
            ),
            RowBuilder(
                itemCount: damage - mark75,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                }),
            RowBuilder(
                itemCount: mark100 - damage,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      border: Border.all(color: Colors.black),
                      shape: BoxShape.circle,
                    ),
                    height: 10.0,
                    width: 10.0,
                  );
                })
          ],
        );
      }
    }
    //Else
    return Row(
      children: [
        RowBuilder(
            itemCount: mark25,
            itemBuilder: (BuildContext ctxt, int index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.red,
                  border: Border.all(color: Colors.black),
                  shape: BoxShape.circle,
                ),
                height: 10.0,
                width: 10.0,
              );
            }),
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white),
            shape: BoxShape.rectangle,
          ),
          height: 14.0,
          width: 5.0,
        ),
        RowBuilder(
            itemCount: mark50 - mark25,
            itemBuilder: (BuildContext ctxt, int index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.red,
                  border: Border.all(color: Colors.black),
                  shape: BoxShape.circle,
                ),
                height: 10.0,
                width: 10.0,
              );
            }),
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white),
            shape: BoxShape.rectangle,
          ),
          height: 14.0,
          width: 5.0,
        ),
        RowBuilder(
            itemCount: mark75 - mark50,
            itemBuilder: (BuildContext ctxt, int index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.red,
                  border: Border.all(color: Colors.black),
                  shape: BoxShape.circle,
                ),
                height: 10.0,
                width: 10.0,
              );
            }),
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white),
            shape: BoxShape.rectangle,
          ),
          height: 14.0,
          width: 5.0,
        ),
        RowBuilder(
            itemCount: mark100 - mark75,
            itemBuilder: (BuildContext ctxt, int index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.red,
                  border: Border.all(color: Colors.black),
                  shape: BoxShape.circle,
                ),
                height: 10.0,
                width: 10.0,
              );
            })
      ],
    );
  }
}
