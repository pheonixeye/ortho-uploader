import 'dart:io';

import 'package:cloudinary/cloudinary.dart' hide Response;
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  // 1. Validate Method
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }

  // 2. Validate Origin
  final allowedOriginsEnv = Platform.environment['ALLOWED_ORIGINS'] ?? '';
  final allowedOrigins =
      allowedOriginsEnv.split(',').map((e) => e.trim()).toList();
  final origin = context.request.headers['origin'];

  if (allowedOrigins.isNotEmpty &&
      (origin == null || !allowedOrigins.contains(origin))) {
    return Response(
      statusCode: HttpStatus.forbidden,
      body: 'Origin not allowed',
    );
  }

  // 3. Read Body (Bytes)
  final chunks = await context.request.bytes().toList();
  final byteData = chunks.expand((element) => element).toList();
  if (byteData.isEmpty) {
    return Response(
      statusCode: HttpStatus.badRequest,
      body: 'No file data received',
    );
  }

  // 4. Cloudinary Configuration
  final cloudName = Platform.environment['CLOUDINARY_CLOUD_NAME'];
  final apiKey = Platform.environment['CLOUDINARY_API_KEY'];
  final apiSecret = Platform.environment['CLOUDINARY_API_SECRET'];

  if (cloudName == null || apiKey == null || apiSecret == null) {
    return Response(
      statusCode: HttpStatus.internalServerError,
      body: 'Cloudinary configuration missing',
    );
  }

  final cloudinary = Cloudinary.signedConfig(
    apiKey: apiKey,
    apiSecret: apiSecret,
    cloudName: cloudName,
  );

  try {
    // 5. Upload to Cloudinary
    final response = await cloudinary.upload(
      fileBytes: byteData,
      resourceType: CloudinaryResourceType.image,
      folder: 'ortho_uploads',
      progressCallback: (count, total) {
        // Use a logger in production
      },
    );

    if (response.isSuccessful && response.publicId != null) {
      return Response.json(body: {'public_id': response.publicId});
    } else {
      return Response(
        statusCode: HttpStatus.internalServerError,
        body: 'Upload failed: ${response.error}',
      );
    }
  } catch (e) {
    return Response(
      statusCode: HttpStatus.internalServerError,
      body: 'Upload error: $e',
    );
  }
}
