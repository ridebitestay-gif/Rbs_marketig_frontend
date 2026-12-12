import 'dart:convert';
import 'dart:typed_data';

import 'audio_duration_platform_stub.dart'
    if (dart.library.js_interop) 'audio_duration_platform_web.dart'
    as platform;

/// Reads actual audio duration (in seconds) across WAV, MP4/M4A, OGG, and MP3
/// headers in pure Dart, falling back to browser HTML5 metadata on Web.
class AudioDurationReader {
  AudioDurationReader._();

  static Future<int?> readDurationSeconds(
    Uint8List bytes,
    String fileName,
  ) async {
    final parsed = parseFromBytes(bytes, fileName: fileName);
    if (parsed != null && parsed > 0) return parsed;
    return platform.detectPlatformAudioDurationSeconds(bytes, fileName);
  }

  static int? parseFromBytes(Uint8List bytes, {String fileName = ''}) {
    if (bytes.length < 12) return null;

    // 1. RIFF WAVE (.wav)
    if (_ascii(bytes, 0, 4) == 'RIFF' && _ascii(bytes, 8, 12) == 'WAVE') {
      final wav = _parseWav(bytes);
      if (wav != null) return wav;
    }

    // 2. ISO Base Media / MP4 / M4A (.mp4, .m4a)
    if (_ascii(bytes, 4, 8) == 'ftyp' ||
        fileName.toLowerCase().endsWith('.mp4') ||
        fileName.toLowerCase().endsWith('.m4a')) {
      final mp4 = _parseMp4(bytes);
      if (mp4 != null) return mp4;
    }

    // 3. Ogg Vorbis / Opus (.ogg)
    if (_ascii(bytes, 0, 4) == 'OggS') {
      final ogg = _parseOgg(bytes);
      if (ogg != null) return ogg;
    }

    // 4. MP3 (ID3v2 or MPEG Audio sync)
    if (_ascii(bytes, 0, 3) == 'ID3' ||
        fileName.toLowerCase().endsWith('.mp3') ||
        (bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0)) {
      final mp3 = _parseMp3(bytes);
      if (mp3 != null) return mp3;
    }

    return null;
  }

  static int? _parseWav(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    var offset = 12;
    int byteRate = 0;
    int dataSize = 0;

    while (offset + 8 <= bytes.length) {
      final id = _ascii(bytes, offset, offset + 4);
      final chunkSize = bd.getUint32(offset + 4, Endian.little);
      final payloadStart = offset + 8;
      if (payloadStart + chunkSize > bytes.length) break;

      if (id == 'fmt ' && chunkSize >= 16) {
        byteRate = bd.getUint32(payloadStart + 8, Endian.little);
      } else if (id == 'data') {
        dataSize = chunkSize;
      }

      if (byteRate > 0 && dataSize > 0) {
        return (dataSize / byteRate).round().clamp(1, 86400);
      }
      offset = payloadStart + chunkSize + (chunkSize.isOdd ? 1 : 0);
    }
    return null;
  }

  static int? _parseMp4(Uint8List bytes) {
    final moov = _findMp4Box(bytes, 0, bytes.length, 'moov');
    if (moov == null) return null;
    final mvhd = _findMp4Box(bytes, moov.$1, moov.$2, 'mvhd');
    if (mvhd == null) return null;

    final start = mvhd.$1;
    final end = mvhd.$2;
    if (start >= end) return null;

    final bd = ByteData.sublistView(bytes);
    final version = bytes[start];
    if (version == 0 && start + 20 <= end) {
      final timescale = bd.getUint32(start + 12, Endian.big);
      final duration = bd.getUint32(start + 16, Endian.big);
      if (timescale > 0 && duration > 0) {
        return (duration / timescale).round().clamp(1, 86400);
      }
    } else if (version == 1 && start + 32 <= end) {
      final timescale = bd.getUint32(start + 20, Endian.big);
      final high = bd.getUint32(start + 24, Endian.big);
      final low = bd.getUint32(start + 28, Endian.big);
      final duration = (high * 4294967296.0) + low;
      if (timescale > 0 && duration > 0) {
        return (duration / timescale).round().clamp(1, 86400);
      }
    }
    return null;
  }

  static (int, int)? _findMp4Box(
    Uint8List bytes,
    int start,
    int end,
    String targetType,
  ) {
    final bd = ByteData.sublistView(bytes);
    var offset = start;
    while (offset + 8 <= end) {
      final size32 = bd.getUint32(offset, Endian.big);
      final type = _ascii(bytes, offset + 4, offset + 8);
      var headerSize = 8;
      int boxSize;
      if (size32 == 1) {
        if (offset + 16 > end) break;
        final high = bd.getUint32(offset + 8, Endian.big);
        final low = bd.getUint32(offset + 12, Endian.big);
        boxSize = (high * 0x100000000) + low;
        headerSize = 16;
      } else if (size32 == 0) {
        boxSize = end - offset;
      } else {
        boxSize = size32;
      }
      if (boxSize < headerSize || offset + boxSize > end) break;
      if (type == targetType) {
        return (offset + headerSize, offset + boxSize);
      }
      offset += boxSize;
    }
    return null;
  }

  static int? _parseOgg(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    int sampleRate = 0;

    final scanLimit = bytes.length < 4096 ? bytes.length : 4096;
    for (var i = 0; i + 16 <= scanLimit; i++) {
      if (_ascii(bytes, i, i + 6) == 'vorbis' && i + 15 <= scanLimit) {
        sampleRate = bd.getUint32(i + 11, Endian.little);
        break;
      }
      if (_ascii(bytes, i, i + 8) == 'OpusHead') {
        sampleRate = 48000;
        break;
      }
    }
    if (sampleRate <= 0) return null;

    for (var i = bytes.length - 14; i >= 0; i--) {
      if (bytes[i] == 0x4F &&
          bytes[i + 1] == 0x67 &&
          bytes[i + 2] == 0x67 &&
          bytes[i + 3] == 0x53) {
        final low = bd.getUint32(i + 6, Endian.little);
        final high = bd.getUint32(i + 10, Endian.little);
        if (low == 0xFFFFFFFF && high == 0xFFFFFFFF) continue;
        final granulePos = (high * 4294967296.0) + low;
        if (granulePos > 0) {
          return (granulePos / sampleRate).round().clamp(1, 86400);
        }
      }
    }
    return null;
  }

  static int? _parseMp3(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    var offset = 0;
    if (_ascii(bytes, 0, 3) == 'ID3' && bytes.length >= 10) {
      final tagSize =
          ((bytes[6] & 0x7F) << 21) |
          ((bytes[7] & 0x7F) << 14) |
          ((bytes[8] & 0x7F) << 7) |
          (bytes[9] & 0x7F);
      offset = 10 + tagSize;
    }

    const mpeg1L3Bitrates = [
      0,
      32,
      40,
      48,
      56,
      64,
      80,
      96,
      112,
      128,
      160,
      192,
      224,
      256,
      320,
      0,
    ];
    const mpeg2L3Bitrates = [
      0,
      8,
      16,
      24,
      32,
      40,
      48,
      56,
      64,
      80,
      96,
      112,
      128,
      144,
      160,
      0,
    ];
    const mpeg1SampleRates = [44100, 48000, 32000, 0];
    const mpeg2SampleRates = [22050, 24000, 16000, 0];
    const mpeg25SampleRates = [11025, 12000, 8000, 0];

    final limit = (offset + 65536) < bytes.length
        ? offset + 65536
        : bytes.length;
    for (var i = offset; i + 4 <= limit; i++) {
      if (bytes[i] != 0xFF || (bytes[i + 1] & 0xE0) != 0xE0) continue;

      final b1 = bytes[i + 1];
      final b2 = bytes[i + 2];
      final b3 = bytes[i + 3];
      final versionBits = (b1 >> 3) & 0x03; // 3=MPEG1, 2=MPEG2, 0=MPEG2.5
      final layerBits = (b1 >> 1) & 0x03; // 1=Layer III
      final bitrateIdx = (b2 >> 4) & 0x0F;
      final srIdx = (b2 >> 2) & 0x03;
      final channelMode = (b3 >> 6) & 0x03;

      if (versionBits == 1 ||
          layerBits == 0 ||
          bitrateIdx == 0 ||
          bitrateIdx == 15 ||
          srIdx == 3) {
        continue;
      }

      final sampleRate = switch (versionBits) {
        3 => mpeg1SampleRates[srIdx],
        2 => mpeg2SampleRates[srIdx],
        _ => mpeg25SampleRates[srIdx],
      };
      if (sampleRate == 0) continue;

      final isMpeg1 = versionBits == 3;
      final samplesPerFrame = layerBits == 3
          ? 384
          : (layerBits == 2 || isMpeg1 ? 1152 : 576);
      final bitrateKbps = isMpeg1
          ? mpeg1L3Bitrates[bitrateIdx]
          : mpeg2L3Bitrates[bitrateIdx];
      if (bitrateKbps == 0) continue;

      // Check Xing / Info VBR header inside this first frame
      final sideInfoSize = isMpeg1
          ? (channelMode == 3 ? 17 : 32)
          : (channelMode == 3 ? 9 : 17);
      final xingOffset = i + 4 + sideInfoSize;
      if (xingOffset + 12 <= bytes.length) {
        final tag = _ascii(bytes, xingOffset, xingOffset + 4);
        if (tag == 'Xing' || tag == 'Info') {
          final flags = bd.getUint32(xingOffset + 4, Endian.big);
          if ((flags & 0x01) != 0 && xingOffset + 12 <= bytes.length) {
            final totalFrames = bd.getUint32(xingOffset + 8, Endian.big);
            if (totalFrames > 0) {
              return ((totalFrames * samplesPerFrame) / sampleRate)
                  .round()
                  .clamp(1, 86400);
            }
          }
        }
      }

      // CBR / frame-rate calculation
      var audioLength = bytes.length - i;
      if (bytes.length >= 128 &&
          _ascii(bytes, bytes.length - 128, bytes.length - 125) == 'TAG') {
        audioLength -= 128;
      }
      if (audioLength > 0) {
        return ((audioLength * 8) / (bitrateKbps * 1000)).round().clamp(
          1,
          86400,
        );
      }
    }
    return null;
  }

  static String _ascii(Uint8List bytes, int start, int end) {
    if (start < 0 || end > bytes.length || start >= end) return '';
    return latin1.decode(bytes.sublist(start, end), allowInvalid: true);
  }
}
