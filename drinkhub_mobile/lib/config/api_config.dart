import 'package:flutter/foundation.dart';

class ApiConfig {
      static String get baseUrl {
        if (kIsWeb) {
          return 'http://localhost:5000/api';
        }

        // Untuk HP fisik di Wi-Fi yang sama:
        return 'http://10.2.12.154:5000/api';
      }}