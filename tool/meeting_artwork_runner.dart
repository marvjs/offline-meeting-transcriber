import 'dart:io';

/// Uses the same deterministic artwork source as the Python installer.
/// Python 3 is already required by the create_app.py project workflow.
void generateMeetingArtwork(String kind, List<String> arguments) {
  if (arguments.length > 1) {
    stderr.writeln('Usage: dart run tool/generate_...dart [output path]');
    exitCode = 2;
    return;
  }
  final toolDir = File.fromUri(Platform.script).parent;
  final script = File('${toolDir.path}${Platform.pathSeparator}generate_meeting_artwork.py');
  final python = Platform.environment['PYTHON'] ??
      (Platform.isWindows ? 'python' : 'python3');
  try {
    final result = Process.runSync(python, [
      '-X', 'utf8', script.path, kind,
      if (arguments.isNotEmpty) ...['--output', arguments.first],
    ]);
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    exitCode = result.exitCode;
  } on ProcessException catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}
