import 'dart:ui';
import 'package:path_parsing/path_parsing.dart';

class FlutterPathProxy extends PathProxy {
  FlutterPathProxy({Path? p}) : _path = p ?? Path();

  final Path _path;
  Path get path => _path;

  @override
  void close() => _path.close();

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => _path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void lineTo(double x, double y) => _path.lineTo(x, y);

  @override
  void moveTo(double x, double y) => _path.moveTo(x, y);
}

Path parseSvgPathData(String svg) {
  if (svg.isEmpty) return Path();
  final SvgPathStringSource parser = SvgPathStringSource(svg);
  final FlutterPathProxy proxy = FlutterPathProxy();
  final SvgPathNormalizer normalizer = SvgPathNormalizer();
  for (PathSegmentData seg in parser.parseSegments()) {
    normalizer.emitSegment(seg, proxy);
  }
  return proxy.path;
}
