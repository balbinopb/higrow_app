import 'package:logger/logger.dart';

/// App-wide logger.
///
/// Uses the default [DevelopmentFilter], so nothing is printed in release
/// builds.
final logger = Logger();
