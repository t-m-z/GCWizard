/// Chef-Rezepte ausführen.
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/randomizer/seeded_random.dart';
import 'recipe.dart';

/// Ein Wert in einer Schüssel oder Form. Flüssiges wird als Zeichen
/// ausgegeben, Festes als Zahl.
typedef _Value = ({BigInt amount, bool liquid});

/// Schüsseln oder Formen; der letzte Wert liegt oben. Fehlt eine Nummer, ist
/// das Gefäß leer.
typedef _Containers = Map<int, List<_Value>>;

/// So viele Werte passen in ein Gefäß.
const _maxValues = 100000;

/// So tief dürfen Beilagen ineinander stecken.
const _maxDepth = 200;

final class ChefKitchen {
  ChefKitchen(this._run, this._book, String input, this._random)
    : _input = RegExp(r'-?\d+')
          .allMatches(input)
          .map((m) => BigInt.parse(m[0]!))
          .iterator;

  final ProgramRun _run;
  final ChefBook _book;
  final Iterator<BigInt> _input;
  final SeededRandom _random;

  /// Anweisung, die gerade ausgeführt wird.
  String sentence = '';

  /// Alles Servierte als Zeichen gelesen, wenn das einen Text ergibt; sonst
  /// leer. Hilft, wenn im Rezept das Verflüssigen fehlt.
  String get asText {
    if (_served.length < 3 || _served.every((value) => value.liquid)) return '';
    final codes = [for (final value in _served) value.amount.toInt()];
    return codes.every(_isPrintable) ? String.fromCharCodes(codes) : '';
  }

  static bool _isPrintable(int code) =>
      code == 10 ||
      code == 13 ||
      code >= 32 && code < 127 ||
      code >= 160 && code < 256;

  final _served = <_Value>[];
  var _dishes = 0;

  Future<void> cook() async {
    await _cook(_book.main, {}, {}, 0);
  }

  /// Kocht [recipe] mit eigenen Gefäßen und liefert die erste Schüssel.
  Future<List<_Value>> _cook(
    ChefRecipe recipe,
    _Containers bowls,
    _Containers dishes,
    int depth,
  ) async {
    if (depth > _maxDepth) throw const ProgramStopped('error_chef_depth');
    final amounts = {
      for (final MapEntry(:key, :value) in recipe.ingredients.entries)
        key: value,
    };
    final steps = recipe.steps;
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      sentence = step.sentence;
      if (_run.step()) await _run.pause();
      final bowl = bowls.putIfAbsent(step.bowl, () => []);
      final name = step.ingredient ?? '';

      BigInt amount() =>
          amounts[name]!.amount ??
          (throw const ProgramStopped('error_chef_no_amount'));
      void push(_Value value) {
        if (bowl.length >= _maxValues)
          throw const ProgramStopped('error_chef_too_large');
        bowl.add(value);
      }

      void change(BigInt Function(BigInt top) calculate) {
        final (amount: top, :liquid) = _top(bowl);
        final result = calculate(top);
        // Ohne Grenze würde die Zahl in einer Schleife beliebig lang.
        if (result.bitLength > 4096)
          throw const ProgramStopped('error_chef_too_large');
        bowl.last = (amount: result, liquid: liquid);
      }

      switch (step.action) {
        case ChefAction.take:
          if (!_input.moveNext()) throw ProgramStopped.noInput;
          amounts[name] = (
            amount: _input.current,
            liquid: amounts[name]!.liquid,
          );
        case ChefAction.put:
          push((amount: amount(), liquid: amounts[name]!.liquid));
        case ChefAction.fold:
          amounts[name] = _top(bowl);
          bowl.removeLast();
        case ChefAction.add:
          change((top) => top + amount());
        case ChefAction.remove:
          change((top) => top - amount());
        case ChefAction.combine:
          change((top) => top * amount());
        case ChefAction.divide:
          change(
            (top) => amount() == BigInt.zero
                ? throw ProgramStopped.division
                : top ~/ amount(),
          );
        case ChefAction.addDry:
          push((
            amount: amounts.values
                .where((value) => !value.liquid)
                .fold(BigInt.zero, (sum, v) => sum + (v.amount ?? BigInt.zero)),
            liquid: false,
          ));
        case ChefAction.liquefy:
          amounts[name] = (amount: amounts[name]!.amount, liquid: true);
        case ChefAction.liquefyBowl:
          _liquefy(bowl);
        case ChefAction.simmer:
          _liquefy(bowl);
          _liquefy(dishes[0] ?? []);
        case ChefAction.stir:
          _stir(bowl, step.number!);
        case ChefAction.stirInto:
          final depth = amount();
          _stir(
            bowl,
            depth.isNegative
                ? 0
                : depth > BigInt.from(_maxValues)
                ? _maxValues
                : depth.toInt(),
          );
        case ChefAction.mix:
          _top(bowl);
          for (var last = bowl.length - 1; last > 0; last--) {
            final other = _random.nextInt(last + 1);
            final value = bowl[last];
            bowl[last] = bowl[other];
            bowl[other] = value;
          }
        case ChefAction.clean:
          bowl.clear();
        case ChefAction.pour:
          _pour(bowl, dishes.putIfAbsent(step.dish, () => []));
        case ChefAction.loop:
          // Die Beschreibung sagt „ungleich null“. Verbreitete Rezepte und
          // Interpreter hören aber auch bei negativen Werten auf.
          if (amount() <= BigInt.zero) i = step.jump;
        case ChefAction.loopEnd:
          if (step.ingredient != null) {
            amounts[name] = (
              amount: amount() - BigInt.one,
              liquid: amounts[name]!.liquid,
            );
          }
          i = step.jump - 1;
        case ChefAction.setAside:
          i = step.jump;
        case ChefAction.serveWith:
          final sideDish = _book.sideDishes[step.name];
          if (sideDish == null) {
            throw const ProgramStopped('error_chef_side_dish');
          }
          await _run.pause();
          // Die Beilage arbeitet mit Kopien aller Gefäße.
          final result = await _cook(
            sideDish,
            _copy(bowls),
            _copy(dishes),
            depth + 1,
          );
          _pour(result, bowls.putIfAbsent(0, () => []));
        case ChefAction.refrigerate:
          _serve(dishes, step.number ?? 0);
          return bowls[0] ?? [];
        case ChefAction.remark:
          break;
      }
    }
    _serve(dishes, recipe.serves ?? 0);
    return bowls[0] ?? [];
  }

  static _Containers _copy(_Containers containers) => {
    for (final MapEntry(:key, :value) in containers.entries) key: [...value],
  };

  static _Value _top(List<_Value> bowl) => bowl.isEmpty
      ? throw const ProgramStopped('error_chef_bowl_empty')
      : bowl.last;

  static void _liquefy(List<_Value> container) {
    for (final (i, value) in container.indexed) {
      container[i] = (amount: value.amount, liquid: true);
    }
  }

  static void _pour(List<_Value> from, List<_Value> to) {
    if (from.length + to.length > _maxValues)
      throw const ProgramStopped('error_chef_too_large');
    to.addAll(from);
  }

  /// Der oberste Wert sinkt um [depth] Plätze, höchstens bis zum Boden.
  static void _stir(List<_Value> bowl, int depth) {
    final top = _top(bowl);
    bowl.removeLast();
    bowl.insert(depth > bowl.length ? 0 : bowl.length - depth, top);
  }

  /// Gibt die ersten [count] Formen aus, jede in einer eigenen Zeile.
  void _serve(_Containers dishes, int count) {
    for (final number in dishes.keys.toList()..sort()) {
      final dish = dishes[number]!;
      if (number >= count || dish.isEmpty) continue;
      if (_dishes++ > 0) _run.write('\n');
      for (final value in dish.reversed) {
        if (value.liquid) {
          _run.writeCode(value.amount.isValidInt ? value.amount.toInt() : -1);
        } else {
          _run.write('${value.amount}');
        }
        _served.add(value);
      }
      dish.clear();
    }
  }
}
