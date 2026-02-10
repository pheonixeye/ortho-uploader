import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart' as shelf_cors;

Handler middleware(Handler handler) {
  return handler.use(requestLogger()).use(
    fromShelfMiddleware(
      shelf_cors.corsHeaders(
        headers: {
          shelf_cors.ACCESS_CONTROL_ALLOW_METHODS: 'GET, POST, OPTIONS',
          shelf_cors.ACCESS_CONTROL_ALLOW_HEADERS: 'Origin, Content-Type',
        },
        originChecker: (String origin) {
          final allowedOriginsEnv =
              Platform.environment['ALLOWED_ORIGINS'] ?? '';
          if (allowedOriginsEnv.isEmpty) return true;
          final allowedOrigins =
              allowedOriginsEnv.split(',').map((e) => e.trim()).toList();
          return allowedOrigins.contains(origin);
        },
      ),
    ),
  );
}
