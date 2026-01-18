import 'package:flutter/painting.dart';
import 'package:flutter_svg_to_widget_converter/src/domain/entities/svg_node.dart';
import 'package:xml/xml.dart';

class SvgXmlParser {
  SvgRootNode parse(String svgString) {
    final document = XmlDocument.parse(svgString);
    final svgElement = document.rootElement;

    if (svgElement.name.local != 'svg') {
      throw Exception('Root element is not <svg>');
    }

    final width =
        double.tryParse(svgElement.getAttribute('width') ?? '') ?? 100;
    final height =
        double.tryParse(svgElement.getAttribute('height') ?? '') ?? 100;
    final viewBoxStr = svgElement.getAttribute('viewBox');
    Rect viewBox;
    if (viewBoxStr != null) {
      final parts = viewBoxStr
          .split(RegExp(r'[ ,]+'))
          .map(double.parse)
          .toList();
      viewBox = Rect.fromLTWH(parts[0], parts[1], parts[2], parts[3]);
    } else {
      viewBox = Rect.fromLTWH(0, 0, width, height);
    }

    return SvgRootNode(
      attributes: _getAttributes(svgElement),
      children: _parseChildren(svgElement),
      width: width,
      height: height,
      viewBox: viewBox,
    );
  }

  List<SvgNode> _parseChildren(XmlElement element) {
    return element.children
        .whereType<XmlElement>()
        .map(_parseElement)
        .whereType<SvgNode>()
        .toList();
  }

  SvgNode? _parseElement(XmlElement element) {
    final name = element.name.local;
    final attrs = _getAttributes(element);

    switch (name) {
      case 'path':
        return SvgPathNode(
          attributes: attrs,
          children: _parseChildren(element),
          pathData: element.getAttribute('d') ?? '',
          fillColor: _parseColor(element.getAttribute('fill')),
          strokeColor: _parseColor(element.getAttribute('stroke')),
          strokeWidth: double.tryParse(
            element.getAttribute('stroke-width') ?? '',
          ),
        );
      case 'circle':
        return SvgCircleNode(
          attributes: attrs,
          children: _parseChildren(element),
          cx: double.tryParse(element.getAttribute('cx') ?? '') ?? 0,
          cy: double.tryParse(element.getAttribute('cy') ?? '') ?? 0,
          r: double.tryParse(element.getAttribute('r') ?? '') ?? 0,
          fillColor: _parseColor(element.getAttribute('fill')),
          strokeColor: _parseColor(element.getAttribute('stroke')),
          strokeWidth: double.tryParse(
            element.getAttribute('stroke-width') ?? '',
          ),
        );
      case 'rect':
        return SvgRectNode(
          attributes: attrs,
          children: _parseChildren(element),
          x: double.tryParse(element.getAttribute('x') ?? '') ?? 0,
          y: double.tryParse(element.getAttribute('y') ?? '') ?? 0,
          width: double.tryParse(element.getAttribute('width') ?? '') ?? 0,
          height: double.tryParse(element.getAttribute('height') ?? '') ?? 0,
          rx: double.tryParse(element.getAttribute('rx') ?? ''),
          ry: double.tryParse(element.getAttribute('ry') ?? ''),
          fillColor: _parseColor(element.getAttribute('fill')),
          strokeColor: _parseColor(element.getAttribute('stroke')),
          strokeWidth: double.tryParse(
            element.getAttribute('stroke-width') ?? '',
          ),
        );
      case 'ellipse':
        return SvgEllipseNode(
          attributes: attrs,
          children: _parseChildren(element),
          cx: double.tryParse(element.getAttribute('cx') ?? '') ?? 0,
          cy: double.tryParse(element.getAttribute('cy') ?? '') ?? 0,
          rx: double.tryParse(element.getAttribute('rx') ?? '') ?? 0,
          ry: double.tryParse(element.getAttribute('ry') ?? '') ?? 0,
          fillColor: _parseColor(element.getAttribute('fill')),
          strokeColor: _parseColor(element.getAttribute('stroke')),
          strokeWidth: double.tryParse(
            element.getAttribute('stroke-width') ?? '',
          ),
        );
      case 'g':
      case 'defs':
      case 'clipPath':
        return SvgGroupNode(
          attributes: attrs,
          children: _parseChildren(element),
        );
      default:
        return null;
    }
  }

  Map<String, String> _getAttributes(XmlElement element) {
    return {for (var attr in element.attributes) attr.name.local: attr.value};
  }

  Color? _parseColor(String? colorStr) {
    if (colorStr == null || colorStr == 'none' || colorStr.isEmpty) return null;
    if (colorStr.startsWith('#')) {
      final hex = colorStr.substring(1);
      if (hex.length == 3) {
        final r = hex[0] + hex[0];
        final g = hex[1] + hex[1];
        final b = hex[2] + hex[2];
        return Color(int.parse('FF$r$g$b', radix: 16));
      }
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
    }
    // Named colors mapping
    const namedColors = {
      'red': Color(0xFFFF0000),
      'green': Color(0xFF008000),
      'blue': Color(0xFF0000FF),
      'black': Color(0xFF000000),
      'white': Color(0xFFFFFFFF),
      'yellow': Color(0xFFFFFF00),
      'orange': Color(0xFFFFA500),
      'purple': Color(0xFF800080),
      'pink': Color(0xFFFFC0CB),
      'gray': Color(0xFF808080),
      'grey': Color(0xFF808080),
    };
    return namedColors[colorStr.toLowerCase()];
  }
}
