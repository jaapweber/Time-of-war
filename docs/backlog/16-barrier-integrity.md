# Bug: integrity-verlies van barriers wijkt af van de spec

Labels: bug, ready-for-agent

## Context

- `damageBarrier` berekent het verlies over de schade vóór de BAR-reductie. De spec gebruikt `BD_after_BAR ÷ BAR`.
- Een barrier met BAR 0 hoort bij elke schadelijke treffer direct vernietigd te worden, maar verliest nu alleen het schadegetal (integrity 10 en 3 schade geeft 7).
- `absorbTopArmorLayer` trekt de volledige schade af zonder door BAR te delen.

De test `reduces barrier integrity and remaining damage` verwacht 8; volgens de spec is dat 9 (2B/6 tegen BAR 4 geeft 4 ÷ 4 = 1).

## Acceptatiecriteria

- [ ] Integrity-verlies volgt `BD_after_BAR ÷ BAR`
- [ ] BAR 0 is na één schadelijke treffer vernietigd
- [ ] `[CHECK PDF: p. 188]` afronding en een eventueel minimum van 1
- [ ] De Cherry Tree- en Shannon-golden tests blijven slagen
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/armor-ba-vehicles.md` §5, pp. 187–188
