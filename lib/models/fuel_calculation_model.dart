class FuelCalculationResult {
  final double fuelRequired;
  final double totalFuelCost;
  final double costPerDistance;
  final double roundTripCost;
  final double monthlyCost;
  final double yearlyCost;
  final double passengerSplitCost;
  final double fuelCostOnly;
  final double tollsAndParkingCost;
  final double otherExpenses;
  final double evChargingCost;
  final bool isEv;
  final String efficiencyStatus;

  FuelCalculationResult({
    required this.fuelRequired,
    required this.totalFuelCost,
    required this.costPerDistance,
    required this.roundTripCost,
    required this.monthlyCost,
    required this.yearlyCost,
    required this.passengerSplitCost,
    required this.fuelCostOnly,
    required this.tollsAndParkingCost,
    required this.otherExpenses,
    required this.evChargingCost,
    required this.isEv,
    required this.efficiencyStatus,
  });

  factory FuelCalculationResult.empty() {
    return FuelCalculationResult(
      fuelRequired: 0.0,
      totalFuelCost: 0.0,
      costPerDistance: 0.0,
      roundTripCost: 0.0,
      monthlyCost: 0.0,
      yearlyCost: 0.0,
      passengerSplitCost: 0.0,
      fuelCostOnly: 0.0,
      tollsAndParkingCost: 0.0,
      otherExpenses: 0.0,
      evChargingCost: 0.0,
      isEv: false,
      efficiencyStatus: 'Moderate',
    );
  }
}
