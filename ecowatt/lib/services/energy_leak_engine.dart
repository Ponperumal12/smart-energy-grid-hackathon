class EnergyLeakResult {
  final bool hasLeak;
  final String? deviceName;
  final double? excessUnits;
  final double? costImpactPerDay;
  final String? description;

  EnergyLeakResult({
    required this.hasLeak,
    this.deviceName,
    this.excessUnits,
    this.costImpactPerDay,
    this.description,
  });
}

class EnergyLeakEngine {
  static const double unitPrice = 0.15;

  static EnergyLeakResult checkLeaks({
    required double actualUnits,
    required double acHours,
    required double solarGeneration,
  }) {
    // Expected units calculation
    double expectedBase = (acHours * 1.5) - solarGeneration;
    
    // To avoid negative expected units if solar is very high
    if (expectedBase < 0) expectedBase = 0;

    if (actualUnits > expectedBase) {
      double excess = actualUnits - expectedBase;
      
      String device;
      String desc;
      
      // Determine device based on anomaly size
      if (excess > 4.0) {
        device = 'Water Geyser';
        desc = 'The AI has detected a "ghost run" event. Your Geyser has been drawing high power for extended minutes without reaching set temperature—typical of a thermostat failure or valve leak.';
      } else {
        device = 'Refrigerator';
        desc = 'The AI noticed abnormal cycling. Your Refrigerator compressor is running longer than expected, indicating impaired sealing or coil freezing.';
      }

      return EnergyLeakResult(
        hasLeak: true,
        deviceName: device,
        excessUnits: excess,
        costImpactPerDay: excess * unitPrice,
        description: desc,
      );
    }

    return EnergyLeakResult(hasLeak: false);
  }
}
