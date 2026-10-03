import 'package:flutter/material.dart';

class NumberLocalizer {
  static final Map<String, String> _marathiHindiDigits = {
    '0': '०',
    '1': '१',
    '2': '२',
    '3': '३',
    '4': '४',
    '5': '५',
    '6': '६',
    '7': '७',
    '8': '८',
    '9': '९',
  };

  /// Localizes standard English digits within a string to the digits of the selected locale (Hindi/Marathi).
  static String localize(String originalText, Locale locale) {
    if (locale.languageCode != 'hi' && locale.languageCode != 'mr') {
      return originalText; // Return standard English for anything else
    }

    String result = originalText;
    _marathiHindiDigits.forEach((key, value) {
      result = result.replaceAll(key, value);
    });
    return result;
  }
}
