import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:http/http.dart' as http;

// Default IP of an ESP32 running as its own access point.
const esp32Host = '192.168.4.1'; //Used for direct board connection
const demoMode = false; // set to false when the ESP32 is connected
//virtual ESP32 URL FOR TESTING
const String baseUrl =
    'http://127.0.0.1:3080/api/gateway/e665b771-95d6-40d8-8e52-38193a837a73::esp32'; //esp connect url

void main() => runApp(
  MaterialApp(
    title: 'ESP32 LED',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color.fromARGB(255, 156, 213, 228),
      brightness: Brightness.light,
    ),
    home: const LedPage(), //Links the main home page (app landing page) to the LedPage class.
  ),
);

class LedPage extends StatefulWidget {
  const LedPage({
    super.key,
  }); //super.key passes an optional widget key to the parent class.

  @override
  State<LedPage> createState() => _LedPageState(); // Stateful because we need to track the LED state.
}

class _LedPageState extends State<LedPage> {
  // State of the LED, blink, and frequency.
  bool _on = false; // Variable tracking whether the LED is on or off.
  bool _blink = false; // Variable tracking whether the LED is blinking or not.
  double _hz = 2; // Variable tracking the frequency of the blinking in Hz.
  bool _busy = false; // Variable tracking if a request is ongoing
  String _status = ''; // Variable to hold the status message for the user.

  // Last state the ESP32 confirmed, used to roll back on failure.
  var _confirmed = (on: false, blink: false, hz: 2.0);

  // Applies the state received from the ESP32 to the local state variables.
  void _applyState(String body) {
    final parts = body.trim().split(','); // e.g. ["1", "0", "250"]
    final ms = int.parse(parts[2]);
    _on = parts[0] == '1';
    _blink = parts[1] == '1';
    final hz = 500 / ms;
    _hz = ((hz * 2).round() / 2).clamp(0.5, 10.0).toDouble();
    _confirmed = (on: _on, blink: _blink, hz: _hz);

    debugPrint(
      'STATE -> on: ${_on ? "ON" : "OFF"}, '
      'blink: ${_blink ? "BLINKING" : "STEADY"}, '
      'ms: $ms (${_hz} Hz)',
    );
    _status =
        '${_on ? "On" : "Off"} · ${_blink ? "Blinking" : "Steady"} · $ms ms';
  }

  // Sends the current state to the ESP32 and updates the local state based on the response.
  Future<void> _send() async {
    if (demoMode) return setState(() {});
    setState(() => _busy = true);
    final next = (on: _on, blink: _blink, hz: _hz);

    // Build URL directly so "::esp32" is NOT altered by .replace()
    final onParam = next.on ? '1' : '0';
    final blinkParam = next.blink ? '1' : '0';
    final msParam = '${(500 / next.hz).round()}';
    final uri = Uri.parse('$baseUrl/set/$onParam/$blinkParam/$msParam');

    debugPrint('SENDING URL: $uri'); //debug line

    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      debugPrint('RESPONSE: ${res.statusCode} -> ${res.body}'); //debug line
      //print returned state of button to console:
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      _applyState(res.body);
    } catch (e) {
      debugPrint('FLUTTER HTTP ERROR: $e');
      if (!mounted) return;
      _on = _confirmed.on;
      _blink = _confirmed.blink;
      _hz = _confirmed.hz;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    if (mounted) setState(() => _busy = false);
  }

  // The big button turns the LED on, or turns everything off.
  void _togglePower() {
    debugPrint('BIG BUTTON TAPPED! Before: _on=$_on');
    setState(() {
      _on = !_on;
    });
    debugPrint('After setState: _on=$_on');
    _send();
  }

  @override
  Widget build(BuildContext context) {
    // Builds the UI of the app.
    final colors = Theme.of(context).colorScheme;
    final active = _on; // 'active' is true when the LED is powered on (steady or blinking).

    return Scaffold(
      //main page is a scaffold
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: active
            ? Color.fromARGB(255, 17, 13, 54)
            : Color.fromARGB(
                255,
                242,
                245,
                247,
              ), //background color changes based on LED state
        child: SafeArea(
          // Ignore taps while a request is in flight.
          child: AbsorbPointer(
            absorbing: _busy,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active
                            ? Color.fromARGB(255, 17, 13, 54)
                            : Color.fromARGB(255, 242, 245, 247),
                        border: Border.all(
                          color: active
                              ? Color.fromARGB(255, 182, 237, 252)
                              : Color.fromARGB(255, 156, 213, 228),
                          width: 1,
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: Color.fromARGB(255, 182, 237, 252),
                                  spreadRadius: 8,
                                  blurRadius: 16,
                                ),
                              ]
                            : null, //no glow when off
                      ),
                      child: SizedBox.square(
                        dimension: 220,
                        child: FilledButton(
                          //creates a button that can be pressed
                          onPressed: _togglePower, //activates toggle function
                          style: FilledButton.styleFrom(
                            shape: const CircleBorder(),
                            backgroundColor: active
                                ? colors.primary
                                : colors.surfaceContainerHighest,
                            foregroundColor: active
                                ? colors.onPrimary
                                : colors.onSurface,
                          ),
                          child: Text(
                            // displays the text on the button
                            _on ? (_blink ? 'Blinking' : 'On') : 'Off',
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    Row(
                      children: [
                        Text(
                          'Blink',
                          style: TextStyle(color: active ? Colors.white : null),
                        ),
                        const SizedBox(width: 8),
                        Switch(
                          //switch widget
                          value: _blink,
                          thumbColor: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.hovered))
                              return const Color.fromARGB(255, 255, 208, 155);
                            return states.contains(WidgetState.selected)
                                ? Colors.white
                                : Colors.grey[300];
                          }),
                          activeTrackColor: Color.fromARGB(255, 243, 153, 117),

                          inactiveTrackColor: Color.fromARGB(
                            255,
                            170,
                            165,
                            159,
                          ),
                          onChanged: (value) {
                            setState(() {
                              _blink = value;
                            });
                            _send();
                          },
                        ),
                        Expanded(
                          child: Slider(
                            value: _hz,
                            min: 0.5,
                            max: 10,
                            divisions: 19,
                            label: '$_hz Hz',
                            activeColor: Color.fromARGB(255, 243, 153, 117),
                            thumbColor: Color.fromARGB(255, 243, 153, 117),
                            overlayColor: WidgetStateProperty.resolveWith((
                              states,
                            ) {
                              if (states.contains(WidgetState.hovered)) {
                                return Colors.white.withValues(
                                  alpha: 0.2,
                                ); // halo on hover
                              }
                              if (states.contains(WidgetState.dragged)) {
                                return Colors.white.withValues(
                                  alpha: 0.3,
                                ); // halo while dragging
                              }
                              return null;
                            }),
                            onChanged: (value) => setState(() => _hz = value),
                            onChangeEnd: (_) => _send(),
                          ),
                        ),
                        SizedBox(
                          width: 52,
                          child: Text(
                            '$_hz Hz',
                            style: TextStyle(
                              color: active ? Colors.white : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _status,
                      style: TextStyle(color: active ? Colors.white : null),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//preview
@Preview(name: 'LED page', size: Size(390, 700))
Widget ledPagePreview() => MaterialApp(
  theme: ThemeData(
    colorSchemeSeed: const Color.fromARGB(255, 115, 186, 205),
    brightness: Brightness.light,
  ),
  home: const LedPage(),
);
