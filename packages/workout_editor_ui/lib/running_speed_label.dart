String runningSpeedLabel(num paceSecondsPerKm) =>
    (3600 / paceSecondsPerKm).toStringAsFixed(1).replaceFirst('.', ',');
