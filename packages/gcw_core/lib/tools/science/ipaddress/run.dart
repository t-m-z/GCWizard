/// IP-Adressen und Netzmasken: das Tool.
library;

import '../../../domain/ip_addresses/ip_addresses.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class IpAddressTool extends CalcTool<IpAddressModel> {
  const IpAddressTool();

  @override
  ToolDefinition get definition => ipAddressDefinition;

  @override
  IpAddressModel create(FieldValues values) =>
      (address: values.text('address'), mask: values.text('mask'));

  @override
  Result<ToolOutput> run(IpAddressModel model, RunContext ctx) =>
      parseIpAddress(model.address, 'address').flatMap(
        (address) => parseSubnetMask(
          model.mask,
          'mask',
        ).map((bits) => subnetOutput(address, bits)),
      );
}

ToolEntry createEntry() => const ToolEntry(IpAddressTool());
