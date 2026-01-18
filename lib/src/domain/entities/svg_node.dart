import 'package:flutter/painting.dart';

abstract class SvgNode {
  final Map<String, String> attributes;
  final List<SvgNode> children;

  SvgNode({required this.attributes, required this.children});
}

class SvgPathNode extends SvgNode {
  final String pathData;
  final Color? fillColor;
  final Color? strokeColor;
  final double? strokeWidth;

  SvgPathNode({
    required super.attributes,
    required super.children,
    required this.pathData,
    this.fillColor,
    this.strokeColor,
    this.strokeWidth,
  });
}

class SvgCircleNode extends SvgNode {
  final double cx;
  final double cy;
  final double r;
  final Color? fillColor;
  final Color? strokeColor;
  final double? strokeWidth;

  SvgCircleNode({
    required super.attributes,
    required super.children,
    required this.cx,
    required this.cy,
    required this.r,
    this.fillColor,
    this.strokeColor,
    this.strokeWidth,
  });
}

class SvgRectNode extends SvgNode {
  final double x;
  final double y;
  final double width;
  final double height;
  final double? rx;
  final double? ry;
  final Color? fillColor;
  final Color? strokeColor;
  final double? strokeWidth;

  SvgRectNode({
    required super.attributes,
    required super.children,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rx,
    this.ry,
    this.fillColor,
    this.strokeColor,
    this.strokeWidth,
  });
}

class SvgEllipseNode extends SvgNode {
  final double cx;
  final double cy;
  final double rx;
  final double ry;
  final Color? fillColor;
  final Color? strokeColor;
  final double? strokeWidth;

  SvgEllipseNode({
    required super.attributes,
    required super.children,
    required this.cx,
    required this.cy,
    required this.rx,
    required this.ry,
    this.fillColor,
    this.strokeColor,
    this.strokeWidth,
  });
}

class SvgGroupNode extends SvgNode {
  SvgGroupNode({required super.attributes, required super.children});
}

class SvgRootNode extends SvgNode {
  final double width;
  final double height;
  final Rect viewBox;

  SvgRootNode({
    required super.attributes,
    required super.children,
    required this.width,
    required this.height,
    required this.viewBox,
  });
}
