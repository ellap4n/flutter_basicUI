#include <WiFi.h>
#include <WebServer.h>

const int LED_PIN = 4; // Pin 4 (D4)

WebServer server(80);

bool ledOn = false;
bool blinking = false;
unsigned long halfPeriodMs = 250;
unsigned long lastToggle = 0;
bool blinkLevel = false;

// helper function to reply to app
String stateReply()
{
  return String(ledOn ? 1 : 0) + "," + String(blinking ? 1 : 0) + "," + String(halfPeriodMs);
}

void handleSet()
{
  String path = server.uri(); // e.g., "/set/1/0/250"

  if (path.startsWith("/set/"))
  {
    String params = path.substring(5); // "1/0/250"
    int firstSlash = params.indexOf('/');
    int secondSlash = params.indexOf('/', firstSlash + 1);

    if (firstSlash != -1 && secondSlash != -1)
    {
      ledOn = params.substring(0, firstSlash) == "1";
      blinking = params.substring(firstSlash + 1, secondSlash) == "1";
      long ms = params.substring(secondSlash + 1).toInt();
      if (ms >= 20)
        halfPeriodMs = ms;
    }
  }
  else
  {
    ledOn = server.arg("on") == "1";
    blinking = server.arg("blink") == "1";
    long ms = server.arg("ms").toInt();
    if (ms >= 20)
      halfPeriodMs = ms;
  }

  if (!ledOn)
  {
    digitalWrite(LED_PIN, LOW);
  }
  else if (!blinking)
  {
    digitalWrite(LED_PIN, HIGH);
  }

  Serial.println("Updated -> on: " + String(ledOn) + ", blink: " + String(blinking) + ", ms: " + String(halfPeriodMs));

  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.send(200, "text/plain", stateReply());
}

void setup()
{
  Serial.begin(115200);
  pinMode(LED_PIN, OUTPUT);

  Serial.print("Connecting to WiFi");
  WiFi.begin("Velxio-GUEST", "");
  while (WiFi.status() != WL_CONNECTED)
  {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nConnected!");

  // Catch both /set/1/0/250 and /set?on=1...
  server.onNotFound([]()
                    {
    if (server.uri().startsWith("/set")) {
      handleSet();
    } else {
      server.sendHeader("Access-Control-Allow-Origin", "*");
      server.send(404, "text/plain", "Not found: " + server.uri());
    } });

  server.begin();
  Serial.print("Server started at: http://");
  Serial.print(WiFi.localIP());
  Serial.println("/");
}

void loop()
{
  server.handleClient();

  if (ledOn && blinking && millis() - lastToggle >= halfPeriodMs)
  {
    lastToggle = millis();
    blinkLevel = !blinkLevel;
    digitalWrite(LED_PIN, blinkLevel);
  }
}
