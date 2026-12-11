import 'package:entrena_ui/entrena_ui.dart';
import 'package:workout_core/running_pace_calculator.dart';

import 'duration_input_formatter.dart';
import 'running_speed_label.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Color _paceMuted(BuildContext context, {bool secondary = false}) =>
    Theme.of(context).brightness == Brightness.dark
    ? (secondary ? Colors.white60 : Colors.white70)
    : Theme.of(context).colorScheme.onSurfaceVariant;

enum _CalculationMode { time, pace }

class RunningPaceCalculatorView extends StatefulWidget {
  const RunningPaceCalculatorView({this.compact = false, super.key});

  final bool compact;

  @override
  State<RunningPaceCalculatorView> createState() =>
      _RunningPaceCalculatorViewState();
}

class _RunningPaceCalculatorViewState extends State<RunningPaceCalculatorView> {
  static const _calculator = RunningPaceCalculator();
  static const _seriesDistances = <double>[
    100,
    200,
    300,
    400,
    500,
    600,
    800,
    1000,
    1200,
    1500,
    1600,
    2000,
  ];
  static final _raceDistances = <double, String>{
    5000: '5 km',
    10000: '10 km',
    21097.5: 'Media maratón',
    42195: 'Maratón',
  };
  static const _seriesSplitOptions = [100, 200, 400, 500, 1000];
  static const _raceSplitOptions = [1000, 5000];

  final _seriesPaceController = TextEditingController(text: '03:40');
  final _racePaceController = TextEditingController(text: '03:40');
  final _seriesDistanceController = TextEditingController(text: '400');
  final _raceDistanceController = TextEditingController(text: '5');
  final _targetTimeController = TextEditingController();
  _CalculationMode _mode = _CalculationMode.time;
  bool _showRaces = false;
  bool _useKilometers = true;
  int? _seriesSplit;
  int? _raceSplit;

  TextEditingController get _paceController =>
      _showRaces ? _racePaceController : _seriesPaceController;
  TextEditingController get _distanceController =>
      _showRaces ? _raceDistanceController : _seriesDistanceController;
  bool get _distanceInKilometers => _showRaces && _useKilometers;
  bool get _calculatingPace => _showRaces && _mode == _CalculationMode.pace;
  int? get _selectedSplit => _showRaces ? _raceSplit : _seriesSplit;
  set _selectedSplit(int? value) {
    if (_showRaces) {
      _raceSplit = value;
    } else {
      _seriesSplit = value;
    }
  }

  @override
  void dispose() {
    _seriesPaceController.dispose();
    _racePaceController.dispose();
    _seriesDistanceController.dispose();
    _raceDistanceController.dispose();
    _targetTimeController.dispose();
    super.dispose();
  }

  double? get _distance {
    final value = double.tryParse(
      _distanceController.text.replaceAll(',', '.'),
    );
    if (value == null || !value.isFinite) return null;
    // La entrada admite décimas de metro, también al convertir desde kilómetros.
    return (value * (_distanceInKilometers ? 1000 : 1) * 10).roundToDouble() /
        10;
  }

  bool _validDistance(double? distance) =>
      distance != null &&
      distance >= 1 &&
      distance <= (_showRaces ? RunningPaceCalculator.maxDistanceMeters : 2000);

  Iterable<int> _splitOptions(double distance) =>
      (distance > 2000 ? _raceSplitOptions : _seriesSplitOptions).where(
        (split) => split < distance,
      );

  void _resetUnavailableSplit() {
    final distance = _distance;
    if (distance == null || !_splitOptions(distance).contains(_selectedSplit)) {
      _selectedSplit = null;
    }
  }

  void _setUnit(bool kilometers) {
    final distance = _distance;
    _useKilometers = kilometers;
    if (distance != null) {
      _distanceController.text = _number(distance / (kilometers ? 1000 : 1));
    }
  }

  RunningPaceCalculation? get _calculation {
    final distance = _distance;
    if (!_validDistance(distance)) return null;
    final split = _selectedSplit ?? _calculator.automaticSplitMeters(distance!);
    if (_calculatingPace) {
      final target = parseDurationInput(_targetTimeController.text);
      if (target == null || target <= 0) return null;
      return _calculator.calculateFromTime(
        totalSeconds: target,
        distanceMeters: distance!,
        splitMeters: split,
      );
    }
    final pace = parseDurationInput(_paceController.text);
    if (pace == null || pace <= 0) return null;
    return _calculator.calculate(
      paceSecondsPerKilometer: pace,
      distanceMeters: distance!,
      splitMeters: split,
    );
  }

  void _selectDistance(double distance) {
    setState(() {
      _distanceController.text = _number(
        distance / (_distanceInKilometers ? 1000 : 1),
      );
      _resetUnavailableSplit();
    });
  }

  Widget _paceInput() => TextField(
    key: const ValueKey('running-pace-input'),
    controller: _paceController,
    keyboardType: TextInputType.number,
    inputFormatters: const [DurationInputFormatter()],
    decoration: InputDecoration(
      labelText: 'Ritmo objetivo',
      hintText: '00:00',
      helperText: widget.compact
          ? 'Min:seg/km · Ej. 3:40'
          : 'Min:seg/km. Escribe, por ejemplo, 3:40',
      prefixIcon: const Icon(Icons.speed_rounded),
    ),
    onChanged: (_) => setState(() {}),
  );

  String _splitLabel(int meters) =>
      _showRaces ? _formatDistance(meters.toDouble()) : '$meters m';

  Widget _modeSelector() => LayoutBuilder(
    builder: (context, constraints) {
      void select(bool races) {
        FocusScope.of(context).unfocus();
        setState(() => _showRaces = races);
      }

      if (widget.compact &&
          constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
              280) {
        return DropdownButtonFormField<bool>(
          key: const ValueKey('running-distance-kind'),
          initialValue: _showRaces,
          isExpanded: true,
          isDense: false,
          itemHeight: null,
          items: const [
            DropdownMenuItem(value: false, child: Text('Series')),
            DropdownMenuItem(value: true, child: Text('Carreras')),
          ],
          onChanged: (value) {
            if (value != null) select(value);
          },
        );
      }
      return SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Series')),
          ButtonSegment(value: true, label: Text('Carreras')),
        ],
        selected: {_showRaces},
        onSelectionChanged: (selection) => select(selection.single),
      );
    },
  );

  Widget _distancePresets(double? distance) => Wrap(
    spacing: 8,
    runSpacing: 7,
    children:
        (_showRaces
                ? _raceDistances
                : {
                    for (final meters in _seriesDistances)
                      meters: _formatDistance(meters),
                  })
            .entries
            .map(
              (preset) => ChoiceChip(
                label: Text(preset.value),
                selected: distance == preset.key,
                onSelected: (_) => _selectDistance(preset.key),
              ),
            )
            .toList(growable: false),
  );

  @override
  Widget build(BuildContext context) {
    final calculation = _calculation;
    final distance = _distance;
    final contents = ListView(
      key: const PageStorageKey('running-pace-fields'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.compact) ...[
                  const Text(
                    'Del ritmo al cronómetro',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _showRaces
                        ? 'Elige la distancia y calcula tu tiempo final o el ritmo para llegar a tu objetivo, con todos los parciales.'
                        : 'Introduce el ritmo por kilómetro y la distancia de la serie. Verás el tiempo final y los pasos acumulados que debes marcar en pista.',
                    style: TextStyle(color: _paceMuted(context), height: 1.4),
                  ),
                  const SizedBox(height: 18),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _modeSelector(),
                        const SizedBox(height: 18),
                        if (!_showRaces) ...[
                          _paceInput(),
                          const SizedBox(height: 18),
                        ],
                        TextField(
                          key: const ValueKey('running-distance-input'),
                          controller: _distanceController,
                          keyboardType: _showRaces
                              ? const TextInputType.numberWithOptions(
                                  decimal: true,
                                )
                              : TextInputType.number,
                          inputFormatters: !_showRaces
                              ? [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(4),
                                ]
                              : [
                                  TextInputFormatter.withFunction((
                                    oldValue,
                                    newValue,
                                  ) {
                                    final pattern = _useKilometers
                                        ? r'^\d{0,6}([,.]\d{0,4})?$'
                                        : r'^\d{0,6}([,.]\d{0,1})?$';
                                    return RegExp(pattern)
                                            .hasMatch(newValue.text)
                                        ? newValue
                                        : oldValue;
                                  }),
                                ],
                          decoration: InputDecoration(
                            labelText: _showRaces || widget.compact
                                ? 'Distancia'
                                : 'Distancia de la serie',
                            suffixText: _showRaces ? null : 'm',
                            suffixIcon: !_showRaces
                                ? null
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: DropdownButton<bool>(
                                      key: const ValueKey(
                                        'running-distance-unit',
                                      ),
                                      value: _useKilometers,
                                      underline: const SizedBox.shrink(),
                                      items: const [
                                        DropdownMenuItem(
                                          value: false,
                                          child: Text('m'),
                                        ),
                                        DropdownMenuItem(
                                          value: true,
                                          child: Text('km'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _setUnit(value));
                                        }
                                      },
                                    ),
                                  ),
                            helperText: _showRaces
                                ? 'Entre 1 m y 100 km'
                                : 'Entre 1 y 2000 m',
                            errorText: !_validDistance(distance)
                                ? 'Introduce una distancia válida'
                                : null,
                            prefixIcon: const Icon(Icons.straighten_rounded),
                          ),
                          onChanged: (_) => setState(_resetUnavailableSplit),
                        ),
                        const SizedBox(height: 14),
                        if (widget.compact)
                          ExpansionTile(
                            key: const PageStorageKey('running-pace-presets'),
                            title: const Text('Distancias habituales'),
                            tilePadding: EdgeInsets.zero,
                            children: [_distancePresets(distance)],
                          )
                        else
                          _distancePresets(distance),
                        if (_showRaces) ...[
                          const SizedBox(height: 22),
                          DropdownButtonFormField<_CalculationMode>(
                            key: const ValueKey('running-calculation-mode'),
                            initialValue: _mode,
                            isExpanded: true,
                            isDense: false,
                            itemHeight: null,
                            decoration: const InputDecoration(
                              labelText: 'Cálculo',
                              prefixIcon: Icon(Icons.calculate_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: _CalculationMode.time,
                                child: Text('Calcular tiempo'),
                              ),
                              DropdownMenuItem(
                                value: _CalculationMode.pace,
                                child: Text('Calcular ritmo'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              FocusScope.of(context).unfocus();
                              setState(() => _mode = value);
                            },
                          ),
                          const SizedBox(height: 18),
                          if (_mode == _CalculationMode.time)
                            _paceInput()
                          else
                            TextField(
                              key: const ValueKey('running-target-time-input'),
                              controller: _targetTimeController,
                              keyboardType: TextInputType.number,
                              inputFormatters: const [DurationInputFormatter()],
                              decoration: InputDecoration(
                                labelText: 'Tiempo objetivo',
                                hintText: '00:00',
                                helperText: 'Min:seg, por ejemplo 6:20. Para horas: 1:30:00',
                                helperMaxLines: 4,
                                errorText:
                                    _targetTimeController.text.isNotEmpty &&
                                        (parseDurationInput(
                                                  _targetTimeController.text,
                                                ) ??
                                                0) <=
                                            0
                                    ? 'Introduce un tiempo válido mayor que cero'
                                    : null,
                                prefixIcon: const Icon(Icons.timer_outlined),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                        ],
                        if (_validDistance(distance) && distance! > 100) ...[
                          const SizedBox(height: 22),
                          const Text(
                            'Parciales',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedSplit == null
                                ? 'Automático · cada ${_splitLabel(_calculator.automaticSplitMeters(distance))}'
                                : 'Cada ${_splitLabel(_selectedSplit!)}',
                            style: TextStyle(
                              color: _paceMuted(context, secondary: true),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 8,
                            runSpacing: 7,
                            children: [
                              ChoiceChip(
                                label: const Text('Auto'),
                                selected: _selectedSplit == null,
                                onSelected: (_) =>
                                    setState(() => _selectedSplit = null),
                              ),
                              ..._splitOptions(distance).map(
                                (split) => ChoiceChip(
                                  label: Text(_splitLabel(split)),
                                  selected: _selectedSplit == split,
                                  onSelected: (_) =>
                                      setState(() => _selectedSplit = split),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (calculation != null)
                  _ResultCard(
                    calculation: calculation,
                    showPace: _calculatingPace,
                    isSeries: !_showRaces,
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        !_showRaces
                            ? 'Revisa el ritmo y la distancia para calcular la serie.'
                            : _mode == _CalculationMode.time
                            ? 'Revisa el ritmo y la distancia para calcular el tiempo.'
                            : 'Introduce la distancia y el tiempo objetivo para calcular el ritmo.',
                        style: TextStyle(color: _paceMuted(context)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    if (!widget.compact) return contents;
    return Column(
      children: [
        if (calculation != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _calculatingPace
                            ? 'Ritmo necesario'
                            : 'Tiempo para ${_formatDistance(calculation.distanceMeters)}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _calculatingPace
                              ? _paceLabel(calculation.paceSecondsPerKilometer)
                              : _clock(calculation.totalSeconds),
                          key: const ValueKey('running-compact-result'),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: contents),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.calculation,
    required this.showPace,
    required this.isSeries,
  });

  final RunningPaceCalculation calculation;
  final bool showPace;
  final bool isSeries;

  @override
  Widget build(BuildContext context) {
    final hasIntermediateSplits = calculation.splits.length > 1;
    final pace = calculation.paceSecondsPerKilometer;
    final speed = runningSpeedLabel(pace);
    String distanceLabel(double meters) =>
        isSeries ? '${_number(meters)} m' : _formatDistance(meters);
    return Card(
      key: const ValueKey('running-pace-result'),
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF21130E)
          : context.visuals.surfaceWarm,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              showPace
                  ? 'Ritmo necesario'
                  : isSeries
                  ? 'Tiempo de la serie'
                  : 'Tiempo total',
              style: TextStyle(
                color: _paceMuted(context),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                showPace
                    ? _paceLabel(calculation.paceSecondsPerKilometer)
                    : _clock(calculation.totalSeconds),
                key: ValueKey(
                  showPace ? 'running-required-pace' : 'running-total-time',
                ),
                style: TextStyle(
                  color: context.readableAccent(const Color(0xFFFF8A50)),
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                text: showPace
                    ? '${distanceLabel(calculation.distanceMeters)} en ${_clock(calculation.totalSeconds)} · '
                    : '${distanceLabel(calculation.distanceMeters)} a ${_paceLabel(pace)} · ',
                children: [
                  TextSpan(
                    text: '$speed km/h',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.greenAccent
                          : context.visuals.success,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              style: TextStyle(color: _paceMuted(context, secondary: true)),
            ),
            if (showPace &&
                calculation.paceSecondsPerKilometer !=
                    calculation.paceSecondsPerKilometer.round()) ...[
              const SizedBox(height: 8),
              Text(
                'Ritmo aproximado al segundo. Los parciales conservan tu tiempo objetivo.',
                style: TextStyle(
                  color: _paceMuted(context, secondary: true),
                  fontSize: 12,
                ),
              ),
            ],
            if (hasIntermediateSplits) ...[
              const SizedBox(height: 22),
              const Divider(),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  const headingStyle = TextStyle(fontWeight: FontWeight.w800);
                  final scaler = MediaQuery.textScalerOf(context);
                  final heading = TextPainter(
                    text: TextSpan(
                      text: 'Acumulado',
                      style: DefaultTextStyle.of(context).style
                          .merge(headingStyle),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                  )..layout();
                  final headingFits =
                      heading.width <= (constraints.maxWidth - 16) / 3;
                  heading.dispose();
                  final compact =
                      !headingFits ||
                      constraints.maxWidth / (scaler.scale(14) / 14) < 270;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!compact) ...[
                        const Row(
                          children: [
                            Expanded(child: Text('Paso', style: headingStyle)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tramo',
                                textAlign: TextAlign.center,
                                style: headingStyle,
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Acumulado',
                                textAlign: TextAlign.end,
                                style: headingStyle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      ...calculation.splits.map((split) {
                        final step =
                            split.distanceMeters == calculation.distanceMeters
                            ? '${distanceLabel(split.distanceMeters)} · meta'
                            : distanceLabel(split.distanceMeters);
                        final segment =
                            '${_clock(split.segmentSeconds)} / ${distanceLabel(split.segmentMeters)}';
                        final cumulative = _clock(split.cumulativeSeconds);
                        const cumulativeStyle = TextStyle(
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        );
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: compact ? 12 : 7,
                          ),
                          child: compact
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      step,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Tramo: $segment',
                                      style: TextStyle(
                                        color: _paceMuted(context),
                                      ),
                                    ),
                                    Text(
                                      'Acumulado: $cumulative',
                                      style: cumulativeStyle,
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(child: Text(step)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        segment,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _paceMuted(context),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        cumulative,
                                        textAlign: TextAlign.end,
                                        style: cumulativeStyle,
                                      ),
                                    ),
                                  ],
                                ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _clock(int totalSeconds) {
  final hours = totalSeconds ~/ 3600;
  final minutes = totalSeconds % 3600 ~/ 60;
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds'
      : '$minutes:$seconds';
}

String _number(double value) => value
    .toStringAsFixed(4)
    .replaceFirst(RegExp(r'0+$'), '')
    .replaceFirst(RegExp(r'\.$'), '')
    .replaceAll('.', ',');

String _formatDistance(double meters) =>
    meters >= 1000 ? '${_number(meters / 1000)} km' : '${_number(meters)} m';

String _paceLabel(double seconds) {
  final rounded = seconds.round();
  if (rounded == 0) return '<0:01/km';
  final prefix = seconds == rounded ? '' : '≈ ';
  return '$prefix${_clock(rounded)}/km';
}
