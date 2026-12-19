enum IrrigationStatus {
  critical,
  monitor,
  adequate,
  unavailable;

  static IrrigationStatus fromReading(Object? value) {
    if (value is! num || !value.isFinite || value < 0 || value > 1) {
      return unavailable;
    }
    if (value < 0.20) return critical;
    if (value <= 0.30) return monitor;
    return adequate;
  }
}
