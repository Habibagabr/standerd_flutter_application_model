import 'dart:ui' as ui;

import 'package:app_upload/app_upload.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Shows an [XFile] (a picked file or a camera photo) as an image, whether
/// it is a file on disk or only bytes (e.g. an Android content URI).
@immutable
class XFileImage extends ImageProvider<XFileImage> {
  const XFileImage(this.file);

  final XFile file;

  @override
  Future<XFileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<XFileImage>(this);

  @override
  ImageStreamCompleter loadImage(XFileImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final Uint8List bytes = await file.readAsBytes();
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  // The same picked file is the same image (cached once).
  @override
  bool operator ==(Object other) =>
      other is XFileImage && identical(other.file, file);

  @override
  int get hashCode => identityHashCode(file);
}
