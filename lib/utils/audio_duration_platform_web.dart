import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<int?> detectPlatformAudioDurationSeconds(
  Uint8List bytes,
  String fileName,
) async {
  final lower = fileName.toLowerCase();
  final mimeType = switch (true) {
    _ when lower.endsWith('.mp4') || lower.endsWith('.m4a') => 'audio/mp4',
    _ when lower.endsWith('.mp3') || lower.endsWith('.mpeg') => 'audio/mpeg',
    _ when lower.endsWith('.wav') => 'audio/wav',
    _ when lower.endsWith('.ogg') => 'audio/ogg',
    _ when lower.endsWith('.webm') => 'audio/webm',
    _ when lower.endsWith('.aac') => 'audio/aac',
    _ => 'audio/*',
  };

  final blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final audio = web.HTMLAudioElement();
  final completer = Completer<int?>();

  StreamSubscription<web.Event>? loadedSub;
  StreamSubscription<web.Event>? errorSub;

  void finish(int? result) {
    loadedSub?.cancel();
    errorSub?.cancel();
    audio.removeAttribute('src');
    web.URL.revokeObjectURL(url);
    if (!completer.isCompleted) {
      completer.complete(result);
    }
  }

  loadedSub = audio.onLoadedMetadata.listen((_) {
    final dur = audio.duration;
    if (dur.isFinite && !dur.isNaN && dur > 0) {
      finish(dur.round().clamp(1, 86400));
    } else {
      finish(null);
    }
  });
  errorSub = audio.onError.listen((_) => finish(null));

  audio.preload = 'metadata';
  audio.src = url;
  audio.load();

  return completer.future.timeout(
    const Duration(seconds: 4),
    onTimeout: () {
      finish(null);
      return null;
    },
  );
}
