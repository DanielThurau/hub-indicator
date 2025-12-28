/*
 * Hub Health Indicator
 * 
 * ESP32-based LED indicator that displays the health status
 * of your Hub infrastructure.
 * 
 * LED Wiring:
 *   GPIO 25 -> Green LED
 *   GPIO 26 -> Blue LED
 *   GPIO 32 -> Yellow LED
 *   GPIO 33 -> Red LED
 */

#include <WiFi.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>
#include "secrets.h"

// LED pins
#define PIN_GREEN 27
#define PIN_BLUE 26
#define PIN_YELLOW 32
#define PIN_RED 33

// Timing configuration
#define HEALTH_POLL_INTERVAL_MS 10000   // Poll health every 10 seconds
#define BLINK_INTERVAL_MS 500           // Blink every 500ms
#define HTTP_TIMEOUT_MS 5000            // HTTP timeout
#define WIFI_RETRY_DELAY_MS 500         // Delay between WiFi retries

// State
String currentLedState = "BLUE_BLINKING";
unsigned long lastHealthPoll = 0;
unsigned long lastBlink = 0;
bool blinkOn = true;

void setup() {
  Serial.begin(115200);
  
  // Wait for serial
  while (!Serial) {
    delay(10);
  }
  delay(1000);
  
  Serial.println();
  Serial.println();
  Serial.println("=========================================");
  Serial.println("Hub Health Indicator v1.0");
  Serial.println("=========================================");
  Serial.println();
  Serial.print("Hub URL: ");
  Serial.println(HUB_URL);
  Serial.println();
  
  // Initialize LED pins
  pinMode(PIN_GREEN, OUTPUT);
  pinMode(PIN_BLUE, OUTPUT);
  pinMode(PIN_YELLOW, OUTPUT);
  pinMode(PIN_RED, OUTPUT);
  
  allLedsOff();
  Serial.println("[LED] Initialized pins 27, 26, 32, 33");
  
  // LED test sequence
  Serial.println("[LED] Testing all LEDs...");
  
  Serial.println("[LED] GREEN");
  setLed(PIN_GREEN, true);
  delay(300);
  setLed(PIN_GREEN, false);
  
  Serial.println("[LED] BLUE");
  setLed(PIN_BLUE, true);
  delay(300);
  setLed(PIN_BLUE, false);
  
  Serial.println("[LED] YELLOW");
  setLed(PIN_YELLOW, true);
  delay(300);
  setLed(PIN_YELLOW, false);
  
  Serial.println("[LED] RED");
  setLed(PIN_RED, true);
  delay(300);
  setLed(PIN_RED, false);
  
  // All on together
  Serial.println("[LED] ALL ON");
  setLed(PIN_GREEN, true);
  setLed(PIN_BLUE, true);
  setLed(PIN_YELLOW, true);
  setLed(PIN_RED, true);
  delay(500);
  allLedsOff();
  
  Serial.println("[LED] Test complete!");
  Serial.println();
  
  // Connect to WiFi
  connectWiFi();
  
  Serial.println();
  Serial.println("[SETUP] Complete!");
  Serial.println("=========================================");
  Serial.println();
}

void loop() {
  unsigned long now = millis();
  
  // Check WiFi connection
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("[WIFI] Disconnected, reconnecting...");
    currentLedState = "RED_BLINKING";
    connectWiFi();
    return;
  }
  
  // Poll health endpoint
  if (now - lastHealthPoll >= HEALTH_POLL_INTERVAL_MS) {
    lastHealthPoll = now;
    fetchHealth();
  }
  
  // Handle LED updates
  updateLeds(now);
}

// ==================== WiFi ====================

void connectWiFi() {
  Serial.print("[WIFI] Connecting to: ");
  Serial.println(WIFI_SSID);
  
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 60) {
    delay(WIFI_RETRY_DELAY_MS);
    Serial.print(".");
    
    // Blink blue while connecting
    blinkOn = !blinkOn;
    setLed(PIN_BLUE, blinkOn);
    attempts++;
  }
  
  Serial.println();
  
  if (WiFi.status() == WL_CONNECTED) {
    allLedsOff();
    Serial.print("[WIFI] Connected! IP: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("[WIFI] Connection failed!");
    currentLedState = "RED_BLINKING";
  }
}

// ==================== Health Check ====================

void fetchHealth() {
  Serial.print("[HEALTH] Fetching: ");
  Serial.println(HUB_URL);
  
  HTTPClient http;
  http.begin(HUB_URL);
  http.setTimeout(HTTP_TIMEOUT_MS);
  
  int httpCode = http.GET();
  
  if (httpCode == 200) {
    String payload = http.getString();
    Serial.println("[HEALTH] Got response");
    
    // Parse JSON
    StaticJsonDocument<1024> doc;
    DeserializationError error = deserializeJson(doc, payload);
    
    if (!error) {
      const char* led = doc["led"];
      if (led) {
        String newState = String(led);
        if (newState != currentLedState) {
          Serial.print("[LED] State: ");
          Serial.print(currentLedState);
          Serial.print(" -> ");
          Serial.println(newState);
        }
        currentLedState = newState;
        
        // Log diagnostics
        logDiagnostics(doc);
      }
    } else {
      Serial.print("[HEALTH] JSON error: ");
      Serial.println(error.c_str());
      currentLedState = "RED_BLINKING";
    }
  } else if (httpCode < 0) {
    Serial.print("[HEALTH] Error: ");
    Serial.println(http.errorToString(httpCode));
    currentLedState = "RED_BLINKING";
  } else {
    Serial.print("[HEALTH] HTTP ");
    Serial.println(httpCode);
    currentLedState = "RED_BLINKING";
  }
  
  http.end();
}

void logDiagnostics(JsonDocument& doc) {
  JsonObject diag = doc["diagnostics"];
  if (!diag) return;
  
  const char* hubStatus = diag["hub"]["status"];
  const char* infraStatus = diag["infrastructure"]["status"];
  
  Serial.print("[DIAG] Hub: ");
  Serial.print(hubStatus ? hubStatus : "?");
  Serial.print(" | Infra: ");
  Serial.print(infraStatus ? infraStatus : "?");
  Serial.print(" | LED: ");
  Serial.println(currentLedState);
}

// ==================== LED Control ====================

void updateLeds(unsigned long now) {
  bool shouldBlink = currentLedState.endsWith("_BLINKING");
  
  if (shouldBlink) {
    if (now - lastBlink >= BLINK_INTERVAL_MS) {
      lastBlink = now;
      blinkOn = !blinkOn;
    }
  } else {
    blinkOn = true;
  }
  
  applyLedState(blinkOn);
}

void applyLedState(bool on) {
  allLedsOff();
  
  if (!on) return;
  
  if (currentLedState.startsWith("GREEN")) {
    setLed(PIN_GREEN, true);
  } else if (currentLedState.startsWith("YELLOW")) {
    setLed(PIN_YELLOW, true);
  } else if (currentLedState.startsWith("RED")) {
    setLed(PIN_RED, true);
  } else if (currentLedState.startsWith("BLUE")) {
    setLed(PIN_BLUE, true);
  }
}

void setLed(int pin, bool on) {
  digitalWrite(pin, on ? HIGH : LOW);
}

void allLedsOff() {
  digitalWrite(PIN_GREEN, LOW);
  digitalWrite(PIN_BLUE, LOW);
  digitalWrite(PIN_YELLOW, LOW);
  digitalWrite(PIN_RED, LOW);
}
