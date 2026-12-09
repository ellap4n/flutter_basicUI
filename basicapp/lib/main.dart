import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:http/http.dart' as http;

// Default IP of an ESP32 running as its own access point.
const esp32Host = '192.168.4.1'; //change
const demoMode = true; // set to false when the ESP32 is connected

void main() => runApp(
  MaterialApp(
    title: 'ESP32 LED',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color.fromARGB(255, 107, 187, 207),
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

  // Last state the ESP32 confirmed, used to roll back on failure.
  var _confirmed = (on: false, blink: false, hz: 2.0);

  Future<void> _send() async {
    if (demoMode) return setState(() {}); // No board: just redraw the screen.
    // Sends current state to ESP32
    setState(() => _busy = true); // blocks taps while the request is loading
    final next = (
      on: _on,
      blink: _blink,
      hz: _hz,
    ); // data record holding current state of the LED, blink, and frequency.
    final uri = Uri.http(esp32Host, '/set', {
      // Creates a URI to send the request to the ESP32.
      'on': next.on ? '1' : '0', // Converts the boolean value of next.on to a string '1' or '0'.
      'blink': next.blink ? '1' : '0', // state of led. Converts the boolean value of next.blink to a string '1' or '0'.
      'ms': '${(500 / next.hz).round()}', // sets the half period of the blinking in milliseconds, calculated by dividing 500 by the frequency in Hz and rounding to the nearest integer.
    });

    try {
      // 'try' function attempts to send request.
      final res = await http.get(uri).timeout(const Duration(seconds: 3)); // Sends a GET request to the ESP32 and waits for a response, with a timeout of 3 seconds.
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}'); // If the response status code is not 200 (OK), throw an exception with the status code.
      _confirmed = next; // If the request is successful, update the confirmed state to the current state.
    } catch (_) {
      //failure scenario
      if (!mounted) return;
      _on = _confirmed.on;
      _blink = _confirmed.blink;
      _hz = _confirmed.hz;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Can't reach the ESP32. Check your Wi-Fi connection."),
        ),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  // The big button turns the LED on, or turns everything off.
  void _togglePower() {
    _on = !_on; // only the button powers the LED; _blink is left as set
    _send(); // Send the new state to the ESP32.
  }

  @override
  Widget build(BuildContext context) {
    // Builds the UI of the app.
    final colors = Theme.of(context).colorScheme;
    final active = _on; // 'active' is true when the LED is powered on (steady or blinking).

    return Scaffold(
      //main page is a scaffold
      body: SafeArea(
        // Ignore taps while a request is in flight.
        child: AbsorbPointer(
          absorbing: _busy,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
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
                  const SizedBox(height: 48),
                  Row(
                    children: [
                      const Text('Blink'),
                      const SizedBox(width: 8),
                      Switch(
                        //switch widget
                        value: _blink,
                        onChanged: (value) {
                          _blink = value; // only chooses blinking or steady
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
                          onChanged: (value) => setState(() => _hz = value),
                          onChangeEnd: (_) => _send(),
                        ),
                      ),
                      SizedBox(width: 52, child: Text('$_hz Hz')),
                    ],
                  ),
                ],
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
