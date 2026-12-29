/// Gemeinsames Netzwerk zweier IP-Adressen: das Tool.
library;

import 'dart:math';

import '../../../domain/ip_addresses/ip_addresses.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class IpAddressMinimumSubnetTool
    extends CalcTool<IpAddressMinimumSubnetModel> {
  const IpAddressMinimumSubnetTool();

  @override
  ToolDefinition get definition => ipAddressMinimumSubnetDefinition;

  @override
  IpAddressMinimumSubnetModel create(FieldValues values) =>
      (first: values.text('first'), second: values.text('second'));

  @override
  Result<ToolOutput> run(IpAddressMinimumSubnetModel model, RunContext ctx) =>
      parseIpAddress(model.first, 'first').flatMap(
        (first) => parseIpAddress(model.second, 'second').map(
          (second) =>
              subnetOutput(min(first, second), commonSubnetBits(first, second)),
        ),
      );
}

ToolEntry createEntry() => const ToolEntry(IpAddressMinimumSubnetTool());
