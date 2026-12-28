import 'package:gooey_controls/gooey_controls.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

/// Demo application for `gooey_controls`.
class ExampleApp extends StatelessWidget {
  /// Creates the app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gooey_controls',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF3B2A72),
      ),
      home: const DemoPage(),
    );
  }
}

/// The pages of the demo.
enum Section {
  /// Live settings for the three controls.
  playground,

  /// The controls in a realistic screen.
  preferences,
}

/// Switches between the playground and the preferences screen.
class DemoPage extends StatefulWidget {
  /// Creates the page.
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  Section _section = Section.playground;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: GooeySegmentedControl<Section>(
                key: const ValueKey<String>('section'),
                expand: true,
                segments: const <GooeySegment<Section>>[
                  GooeySegment<Section>(
                    value: Section.playground,
                    label: 'Playground',
                    icon: Icons.tune,
                  ),
                  GooeySegment<Section>(
                    value: Section.preferences,
                    label: 'Preferences',
                    icon: Icons.person_outline,
                  ),
                ],
                value: _section,
                onChanged: (Section value) => setState(() => _section = value),
              ),
            ),
            Expanded(
              child: _section == Section.playground
                  ? const Playground()
                  : const Preferences(),
            ),
          ],
        ),
      ),
    );
  }
}

/// A period of the demo.
enum Period {
  /// One day.
  day,

  /// One week.
  week,

  /// One month.
  month,
}

const Map<String, Color> _colors = <String, Color>{
  'Pink': Color(0xFFD6246E),
  'Teal': Color(0xFF00897B),
  'Orange': Color(0xFFE65100),
  'Blue': Color(0xFF1E6BD6),
};

const List<GooeyChip<String>> _topics = <GooeyChip<String>>[
  GooeyChip<String>(value: 'design', label: 'Design'),
  GooeyChip<String>(value: 'code', label: 'Code'),
  GooeyChip<String>(value: 'motion', label: 'Motion'),
  GooeyChip<String>(value: 'games', label: 'Games'),
  GooeyChip<String>(value: 'music', label: 'Music'),
  GooeyChip<String>(value: 'travel', label: 'Travel'),
];

/// The three controls with live settings.
class Playground extends StatefulWidget {
  /// Creates the page.
  const Playground({super.key});

  @override
  State<Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<Playground> {
  Period _period = Period.day;
  bool _on = false;
  Set<String> _selected = <String>{'design', 'code'};

  Color _color = _colors.values.first;
  double _gooeyness = 0.5;
  double _duration = 500;
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    final duration = Duration(milliseconds: _duration.round());
    final Color glow = _color.withValues(alpha: 0.4);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Center(
          child: GooeySegmentedControl<Period>(
            key: const ValueKey<String>('period'),
            style: GooeySegmentedStyle(
              color: _color,
              glowColor: glow,
              gooeyness: _gooeyness,
              duration: duration,
            ),
            segments: const <GooeySegment<Period>>[
              GooeySegment<Period>(value: Period.day, label: 'Day'),
              GooeySegment<Period>(value: Period.week, label: 'Week'),
              GooeySegment<Period>(value: Period.month, label: 'Month'),
            ],
            value: _period,
            onChanged: _enabled
                ? (Period value) => setState(() => _period = value)
                : null,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Transform.scale(
            scale: 1.6,
            child: GooeySwitch(
              key: const ValueKey<String>('switch'),
              style: GooeySwitchStyle(
                color: _color,
                activeContentColor: _color,
                glowColor: glow,
                gooeyness: _gooeyness,
                duration: duration,
              ),
              value: _on,
              icon: Icons.close,
              activeIcon: Icons.check,
              semanticLabel: 'Demo switch',
              onChanged: _enabled
                  ? (bool value) => setState(() => _on = value)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 24),
        GooeyChips<String>(
          key: const ValueKey<String>('topics'),
          style: GooeyChipsStyle(
            color: _color,
            glowColor: glow,
            gooeyness: _gooeyness,
            duration: duration,
          ),
          chips: _topics,
          selected: _selected,
          onChanged: _enabled
              ? (Set<String> value) => setState(() => _selected = value)
              : null,
        ),
        const Divider(height: 48),
        const Text('Color'),
        const SizedBox(height: 8),
        GooeyChips<String>(
          multiSelect: false,
          allowEmpty: false,
          style: GooeyChipsStyle(color: _color, glowColor: glow),
          chips: <GooeyChip<String>>[
            for (final String name in _colors.keys)
              GooeyChip<String>(value: name, label: name),
          ],
          selected: <String>{
            _colors.keys.firstWhere((String name) => _colors[name] == _color),
          },
          onChanged: (Set<String> value) =>
              setState(() => _color = _colors[value.single]!),
        ),
        const SizedBox(height: 8),
        Text('Gooeyness ${_gooeyness.toStringAsFixed(1)}'),
        Slider(
          value: _gooeyness,
          activeColor: _color,
          onChanged: (double value) => setState(() => _gooeyness = value),
        ),
        Text('Duration ${_duration.round()} ms'),
        Slider(
          value: _duration,
          min: 200,
          max: 2000,
          activeColor: _color,
          onChanged: (double value) => setState(() => _duration = value),
        ),
        Row(
          children: <Widget>[
            const Expanded(child: Text('Enabled')),
            GooeySwitch(
              key: const ValueKey<String>('enabled'),
              value: _enabled,
              semanticLabel: 'Enabled',
              onChanged: (bool value) => setState(() => _enabled = value),
            ),
          ],
        ),
      ],
    );
  }
}

/// How often mail arrives.
enum Digest {
  /// Never.
  off,

  /// Once a day.
  daily,

  /// Once a week.
  weekly,
}

/// A preferences screen built with the controls and their themes.
class Preferences extends StatefulWidget {
  /// Creates the page.
  const Preferences({super.key});

  @override
  State<Preferences> createState() => _PreferencesState();
}

class _PreferencesState extends State<Preferences> {
  static const Color _teal = Color(0xFF00897B);

  final Map<String, bool> _settings = <String, bool>{
    'Notifications': true,
    'Sounds': false,
    'Offline mode': false,
  };
  Digest _digest = Digest.daily;
  Set<String> _interests = <String>{'motion'};

  @override
  Widget build(BuildContext context) {
    final TextStyle? title = Theme.of(context).textTheme.titleMedium;

    return GooeySwitchTheme(
      data: const GooeySwitchStyle(
        color: _teal,
        activeContentColor: _teal,
        glowColor: Color(0x6600897B),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          for (final MapEntry<String, bool> setting in _settings.entries)
            // Merged so that screen readers read the name with the switch.
            MergeSemantics(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(setting.key),
                trailing: GooeySwitch(
                  key: ValueKey<String>(setting.key),
                  value: setting.value,
                  onChanged: (bool value) =>
                      setState(() => _settings[setting.key] = value),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Email digest', style: title),
          const SizedBox(height: 8),
          GooeySegmentedControl<Digest>(
            key: const ValueKey<String>('digest'),
            expand: true,
            style: const GooeySegmentedStyle(
              color: _teal,
              glowColor: Color(0x6600897B),
            ),
            segments: const <GooeySegment<Digest>>[
              GooeySegment<Digest>(value: Digest.off, label: 'Off'),
              GooeySegment<Digest>(value: Digest.daily, label: 'Daily'),
              GooeySegment<Digest>(value: Digest.weekly, label: 'Weekly'),
            ],
            value: _digest,
            onChanged: (Digest value) => setState(() => _digest = value),
          ),
          const SizedBox(height: 24),
          Text('Interests', style: title),
          const SizedBox(height: 8),
          GooeyChips<String>(
            key: const ValueKey<String>('interests'),
            style: const GooeyChipsStyle(
              color: _teal,
              glowColor: Color(0x6600897B),
            ),
            chips: _topics,
            selected: _interests,
            onChanged: (Set<String> value) =>
                setState(() => _interests = value),
          ),
        ],
      ),
    );
  }
}
