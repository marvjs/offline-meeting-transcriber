// AppPromoForge default web entry point. Native builds use the existing target.
import 'package:flutter/foundation.dart';
import 'main/main_development.dart' as development;

void main() => development.runMeetingApp(captureWeb: kIsWeb);
