/// UFI, der eindeutige Rezepturidentifikator: das Tool.
library;

import '../../../domain/ufi/ufi.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UfiTool extends CodecTool<UfiModel> {
  const UfiTool();

  @override
  ToolDefinition get definition => ufiDefinition;

  @override
  UfiModel create(FieldValues values) => (
    ufi: values.mode == 'decode' ? values.text('ufi') : '',
    country: values.mode == 'encode' ? values.choice('country') : '',
    number: values.mode == 'encode' ? values.text('number') : '',
    formulation: values.mode == 'encode' ? values.integer('formulation') : 0,
  );

  @override
  Result<ToolOutput> encode(UfiModel model, RunContext ctx) {
    var number = model.number.toUpperCase().replaceAll(RegExp(r'[\s.-]'), '');
    if (number.isEmpty) return const Ok(TextOutput(''));
    final country = ufiCountries
        .where((country) => country.id.toLowerCase() == model.country)
        .firstOrNull;
    // Das Länderkürzel darf davor stehen; Griechenland schreibt EL.
    if (country != null && !country.matches(number)) {
      number = number.replaceFirst(
        RegExp(country.id == 'GR' ? '^(?:GR|EL)' : '^${country.id}'),
        '',
      );
    }
    final ufi = encodeUfi(country, number, model.formulation);
    return ufi == null
        ? Err(
            AppException(
              country == null ? 'error_ufi_company' : 'error_ufi_vat',
              fields: const {'field': 'number'},
            ),
          )
        : Ok(TextOutput(ufi));
  }

  @override
  Result<ToolOutput> decode(UfiModel model, RunContext ctx) {
    if (model.ufi.trim().isEmpty) return const Ok(TextOutput(''));
    return decodeUfi(model.ufi, 'ufi').map(
      (ufi) => SectionsOutput([
        (
          labelKey: ufi.country == null ? 'ufi.company' : 'ufi.vat',
          output: TextOutput('${ufi.country?.id ?? ''}${ufi.number}'),
        ),
        (labelKey: 'ufi.formulation', output: TextOutput('${ufi.formulation}')),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(UfiTool());
