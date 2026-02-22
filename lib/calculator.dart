import 'dart:math';

class InputData {
  final double currentKz;
  final double shutdownTime;
  final double calculatedLoad;
  final double nominalVoltage;
  final double economicCurrentDensity;
  final double powerKz;

  const InputData({
    required this.currentKz,
    required this.shutdownTime,
    required this.calculatedLoad,
    required this.nominalVoltage,
    required this.economicCurrentDensity,
    required this.powerKz,
  });
}

class CalculationResults {
  final double designatedCurrentForNormal;
  final double designatedCurrentForEmergency;
  final double economicCrossSection;
  final double section;
  final double ip0;
  final double iSh3;
  final double iSh2;
  final double iShMin3;
  final double iShMin2;
  final double iShN3;
  final double iShN2;
  final double iShNMin3;
  final double iShNMin2;
  final double iLN3;
  final double iLN2;
  final double iLNMin3;
  final double iLNMin2;

  const CalculationResults({
    required this.designatedCurrentForNormal,
    required this.designatedCurrentForEmergency,
    required this.economicCrossSection,
    required this.section,
    required this.ip0,
    required this.iSh3,
    required this.iSh2,
    required this.iShMin3,
    required this.iShMin2,
    required this.iShN3,
    required this.iShN2,
    required this.iShNMin3,
    required this.iShNMin2,
    required this.iLN3,
    required this.iLN2,
    required this.iLNMin3,
    required this.iLNMin2,
  });
}

class Calculator {
  Calculator._();

  static double _roundTo(double value, int decimals) {
    final factor = pow(10, decimals);
    return (value * factor).round() / factor;
  }

  static CalculationResults calculate(InputData input) {
    const sqrt3 = 1.7320508075688772;

    // Завдання 7.1
    final designCurrentForNormal =
        (input.calculatedLoad / 2) / (sqrt3 * input.nominalVoltage);
    final designatedCurrentForEmergency = 2 * designCurrentForNormal;
    final economicCrossSection =
        designCurrentForNormal / input.economicCurrentDensity;

    const cT = 92.0;
    final section =
        (1000 * input.currentKz) * sqrt(input.shutdownTime) / cT;

    // Завдання 7.2
    const averageNominalPointVoltage = 10.5;
    const voltageKzTransformer = 10.5;
    const nominalPowersTransformer = 6.3;

    final xc =
        averageNominalPointVoltage * averageNominalPointVoltage / input.powerKz;
    final xt = (voltageKzTransformer / 100) *
        (averageNominalPointVoltage * averageNominalPointVoltage /
            nominalPowersTransformer);

    final sumX = xc + xt;
    final ip0 = averageNominalPointVoltage / (sqrt3 * sumX);

    // Завдання 7.4
    const rCn = 10.65;
    const xCn = 24.02;
    const rCmin = 34.88;
    const xCmin = 65.68;
    const uKMax = 11.1;
    const uVN = 115.0;
    const uNN = 11.0;
    const sNomT = 6.3;

    final xT = (uKMax * uVN * uVN) / (100 * sNomT);

    final rSh = rCn;
    final xSh = xCn + xT;
    final zSh = sqrt(rSh * rSh + xSh * xSh);

    final rShMin = rCmin;
    final xShMin = xCmin + xT;
    final zShMin = sqrt(rShMin * rShMin + xShMin * xShMin);

    final iSh3 = (uVN * 1000) / (sqrt3 * zSh);
    final iSh2 = iSh3 * sqrt3 / 2;

    final iShMin3 = (uVN * 1000) / (sqrt3 * zShMin);
    final iShMin2 = iShMin3 * sqrt3 / 2;

    final kPr = uNN * uNN / (uVN * uVN);

    final rShN = rSh * kPr;
    final xShN = xSh * kPr;
    final zShN = sqrt(rShN * rShN + xShN * xShN);

    final rShNMin = rShMin * kPr;
    final xShNMin = xShMin * kPr;
    final zShNMin = sqrt(rShNMin * rShNMin + xShNMin * xShNMin);

    final iShN3 = (uNN * 1000) /
        (_roundTo(sqrt3, 2) * _roundTo(zShN - 0.04, 2));
    final iShN2 = iShN3 * _roundTo(sqrt3, 2) / 2;

    final iShNMin3 = (uNN * 1000) /
        (_roundTo(sqrt3, 2) * _roundTo(zShNMin - 0.05, 1));
    final iShNMin2 = iShNMin3 * _roundTo(sqrt3, 2) / 2;

    const r0 = 0.64;
    const x0 = 0.363;

    const lL = 0.2 + 0.35 + 0.2 + 0.6 + 2.0 + 2.55 + 3.37 + 3.1;
    final rL = lL * r0;
    final xL = lL * x0;

    final rEN = rL + rShN;
    final xEN = xL + xShN;
    final zEN = sqrt(rEN * rEN + xEN * xEN);

    final rENMin = rL + rShNMin;
    final xENMin = xL + xShNMin;
    final zENMin = sqrt(rENMin * rENMin + xENMin * xENMin);

    final iLN3 = (uNN * 1000) /
        (_roundTo(sqrt3, 2) * _roundTo(zEN, 2) - 0.03);
    final iLN2 = iLN3 * _roundTo(sqrt3, 2) / 2;

    final iLNMin3 = (uNN * 1000) / (_roundTo(sqrt3, 2) * zENMin);
    final iLNMin2 = iLNMin3 * _roundTo(sqrt3, 2) / 2;

    return CalculationResults(
      designatedCurrentForNormal:
          (designCurrentForNormal * 10).round() / 10,
      designatedCurrentForEmergency:
          designatedCurrentForEmergency.roundToDouble(),
      economicCrossSection: (economicCrossSection * 10).round() / 10,
      section: section.roundToDouble(),
      ip0: (ip0 * 10).round() / 10,
      iSh3: iSh3.roundToDouble(),
      iSh2: iSh2.roundToDouble(),
      iShMin3: iShMin3.roundToDouble(),
      iShMin2: iShMin2.roundToDouble(),
      iShN3: iShN3.roundToDouble(),
      iShN2: iShN2.roundToDouble(),
      iShNMin3: iShNMin3.roundToDouble(),
      iShNMin2: iShNMin2.roundToDouble(),
      iLN3: iLN3.roundToDouble(),
      iLN2: iLN2.roundToDouble(),
      iLNMin3: iLNMin3.roundToDouble(),
      iLNMin2: iLNMin2.roundToDouble(),
    );
  }
}
