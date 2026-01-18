import 'package:flutter/material.dart';

import '../../domain/entities/svg_node.dart';

class DartCodeGenerator {
  int _paintIndex = 0;

  String generate(SvgRootNode root, String className) {
    _paintIndex = 0;
    final buffer = StringBuffer();

    // Header comment for CustomPaint widget
    buffer.writeln("import 'dart:ui' as ui;");
    buffer.writeln();
    buffer.writeln("//Add this CustomPaint widget to the Widget Tree");
    buffer.writeln("CustomPaint(");
    buffer.writeln(
      "    size: Size(${root.width.toInt()}, ${root.height.toInt()}),",
    );
    buffer.writeln("    painter: ${className}Painter(),");
    buffer.writeln(")");
    buffer.writeln();
    buffer.writeln("//Copy this CustomPainter code to the Bottom of the File");
    buffer.writeln("class ${className}Painter extends CustomPainter {");
    buffer.writeln("    @override");
    buffer.writeln("    void paint(Canvas canvas, Size size) {");
    buffer.writeln();

    _generateNodes(root.children, buffer, root.width, root.height);

    buffer.writeln("}");
    buffer.writeln();
    buffer.writeln("@override");
    buffer.writeln("bool shouldRepaint(covariant CustomPainter oldDelegate) {");
    buffer.writeln("    return true;");
    buffer.writeln("}");
    buffer.writeln("}");

    return buffer.toString();
  }

  void _generateNodes(
    List<SvgNode> nodes,
    StringBuffer buffer,
    double svgWidth,
    double svgHeight,
  ) {
    for (var node in nodes) {
      if (node is SvgCircleNode) {
        _generateCircle(node, buffer, svgWidth, svgHeight);
      } else if (node is SvgRectNode) {
        _generateRect(node, buffer, svgWidth, svgHeight);
      } else if (node is SvgEllipseNode) {
        _generateEllipse(node, buffer, svgWidth, svgHeight);
      } else if (node is SvgPathNode) {
        _generatePath(node, buffer, svgWidth, svgHeight);
      } else if (node is SvgGroupNode) {
        _generateNodes(node.children, buffer, svgWidth, svgHeight);
      }
    }
  }

  void _generateCircle(
    SvgCircleNode node,
    StringBuffer buffer,
    double svgWidth,
    double svgHeight,
  ) {
    // Calculate relative coordinates
    final cxRel = node.cx / svgWidth;
    final cyRel = node.cy / svgHeight;
    final rRel = node.r / svgWidth;

    if (node.fillColor != null) {
      final paintName = 'paint_${_paintIndex}_fill';
      buffer.writeln("Paint $paintName = Paint()..style=PaintingStyle.fill;");
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.fillColor!)}.withOpacity(1.0);",
      );
      buffer.writeln(
        "canvas.drawCircle(Offset(size.width*${_formatDouble(cxRel)},size.height*${_formatDouble(cyRel)}),size.width*${_formatDouble(rRel)},$paintName);",
      );
      buffer.writeln();
    }

    if (node.strokeColor != null) {
      final paintName = 'paint_${_paintIndex}_stroke';
      buffer.writeln(
        "Paint $paintName = Paint()..style=PaintingStyle.stroke..strokeWidth=${node.strokeWidth ?? 1};",
      );
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.strokeColor!)}.withOpacity(1.0);",
      );
      buffer.writeln(
        "canvas.drawCircle(Offset(size.width*${_formatDouble(cxRel)},size.height*${_formatDouble(cyRel)}),size.width*${_formatDouble(rRel)},$paintName);",
      );
      buffer.writeln();
    }

    _paintIndex++;
  }

  void _generateRect(
    SvgRectNode node,
    StringBuffer buffer,
    double svgWidth,
    double svgHeight,
  ) {
    final xRel = node.x / svgWidth;
    final yRel = node.y / svgHeight;
    final wRel = node.width / svgWidth;
    final hRel = node.height / svgHeight;

    if (node.fillColor != null) {
      final paintName = 'paint_${_paintIndex}_fill';
      buffer.writeln("Paint $paintName = Paint()..style=PaintingStyle.fill;");
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.fillColor!)}.withOpacity(1.0);",
      );

      if (node.rx != null || node.ry != null) {
        final rxRel = (node.rx ?? node.ry ?? 0) / svgWidth;
        final ryRel = (node.ry ?? node.rx ?? 0) / svgHeight;
        buffer.writeln(
          "canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(size.width*${_formatDouble(xRel)},size.height*${_formatDouble(yRel)},size.width*${_formatDouble(wRel)},size.height*${_formatDouble(hRel)}),bottomRight:Radius.circular(size.width*${_formatDouble(rxRel)}),bottomLeft:Radius.circular(size.width*${_formatDouble(rxRel)}),topLeft:Radius.circular(size.width*${_formatDouble(rxRel)}),topRight:Radius.circular(size.width*${_formatDouble(rxRel)})),$paintName);",
        );
      } else {
        buffer.writeln(
          "canvas.drawRect(Rect.fromLTWH(size.width*${_formatDouble(xRel)},size.height*${_formatDouble(yRel)},size.width*${_formatDouble(wRel)},size.height*${_formatDouble(hRel)}),$paintName);",
        );
      }
      buffer.writeln();
    }

    if (node.strokeColor != null) {
      final paintName = 'paint_${_paintIndex}_stroke';
      buffer.writeln(
        "Paint $paintName = Paint()..style=PaintingStyle.stroke..strokeWidth=${node.strokeWidth ?? 1};",
      );
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.strokeColor!)}.withOpacity(1.0);",
      );

      if (node.rx != null || node.ry != null) {
        final rxRel = (node.rx ?? node.ry ?? 0) / svgWidth;
        buffer.writeln(
          "canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(size.width*${_formatDouble(xRel)},size.height*${_formatDouble(yRel)},size.width*${_formatDouble(wRel)},size.height*${_formatDouble(hRel)}),bottomRight:Radius.circular(size.width*${_formatDouble(rxRel)}),bottomLeft:Radius.circular(size.width*${_formatDouble(rxRel)}),topLeft:Radius.circular(size.width*${_formatDouble(rxRel)}),topRight:Radius.circular(size.width*${_formatDouble(rxRel)})),$paintName);",
        );
      } else {
        buffer.writeln(
          "canvas.drawRect(Rect.fromLTWH(size.width*${_formatDouble(xRel)},size.height*${_formatDouble(yRel)},size.width*${_formatDouble(wRel)},size.height*${_formatDouble(hRel)}),$paintName);",
        );
      }
      buffer.writeln();
    }

    _paintIndex++;
  }

  void _generateEllipse(
    SvgEllipseNode node,
    StringBuffer buffer,
    double svgWidth,
    double svgHeight,
  ) {
    final cxRel = node.cx / svgWidth;
    final cyRel = node.cy / svgHeight;
    final rxRel = node.rx / svgWidth;
    final ryRel = node.ry / svgHeight;

    if (node.fillColor != null) {
      final paintName = 'paint_${_paintIndex}_fill';
      buffer.writeln("Paint $paintName = Paint()..style=PaintingStyle.fill;");
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.fillColor!)}.withOpacity(1.0);",
      );
      buffer.writeln(
        "canvas.drawOval(Rect.fromCenter(center:Offset(size.width*${_formatDouble(cxRel)},size.height*${_formatDouble(cyRel)}),width:size.width*${_formatDouble(rxRel * 2)},height:size.height*${_formatDouble(ryRel * 2)}),$paintName);",
      );
      buffer.writeln();
    }

    if (node.strokeColor != null) {
      final paintName = 'paint_${_paintIndex}_stroke';
      buffer.writeln(
        "Paint $paintName = Paint()..style=PaintingStyle.stroke..strokeWidth=${node.strokeWidth ?? 1};",
      );
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.strokeColor!)}.withOpacity(1.0);",
      );
      buffer.writeln(
        "canvas.drawOval(Rect.fromCenter(center:Offset(size.width*${_formatDouble(cxRel)},size.height*${_formatDouble(cyRel)}),width:size.width*${_formatDouble(rxRel * 2)},height:size.height*${_formatDouble(ryRel * 2)}),$paintName);",
      );
      buffer.writeln();
    }

    _paintIndex++;
  }

  void _generatePath(
    SvgPathNode node,
    StringBuffer buffer,
    double svgWidth,
    double svgHeight,
  ) {
    final pathName = 'path_$_paintIndex';

    buffer.writeln("Path $pathName = Path();");

    // Parse and generate path commands with relative coordinates
    _generatePathCommands(node.pathData, buffer, pathName, svgWidth, svgHeight);

    if (node.fillColor != null) {
      final paintName = 'paint_${_paintIndex}_fill';
      buffer.writeln("Paint $paintName = Paint()..style=PaintingStyle.fill;");
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.fillColor!)}.withOpacity(1.0);",
      );
      buffer.writeln("canvas.drawPath($pathName,$paintName);");
      buffer.writeln();
    }

    if (node.strokeColor != null) {
      final paintName = 'paint_${_paintIndex}_stroke';
      buffer.writeln(
        "Paint $paintName = Paint()..style=PaintingStyle.stroke..strokeWidth=${node.strokeWidth ?? 1};",
      );
      buffer.writeln(
        "$paintName.color = ${_colorToString(node.strokeColor!)}.withOpacity(1.0);",
      );
      buffer.writeln("canvas.drawPath($pathName,$paintName);");
      buffer.writeln();
    }

    _paintIndex++;
  }

  void _generatePathCommands(
    String pathData,
    StringBuffer buffer,
    String pathName,
    double svgWidth,
    double svgHeight,
  ) {
    if (pathData.isEmpty) return;

    // Simple regex-based path parsing for M, L, C, H, V, Z commands
    final commandRegex = RegExp(
      r'([MLHVCSQTAZmlhvcsqtaz])([^MLHVCSQTAZmlhvcsqtaz]*)',
    );
    final matches = commandRegex.allMatches(pathData);

    double currentX = 0;
    double currentY = 0;

    for (final match in matches) {
      final command = match.group(1)!;
      final argsStr = match.group(2)!.trim();
      final args = argsStr.isEmpty
          ? <double>[]
          : argsStr
                .split(RegExp(r'[\s,]+'))
                .where((s) => s.isNotEmpty)
                .map((s) => double.tryParse(s) ?? 0)
                .toList();

      switch (command) {
        case 'M':
          if (args.length >= 2) {
            currentX = args[0];
            currentY = args[1];
            buffer.writeln(
              "$pathName.moveTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'm':
          if (args.length >= 2) {
            currentX += args[0];
            currentY += args[1];
            buffer.writeln(
              "$pathName.moveTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'L':
          if (args.length >= 2) {
            currentX = args[0];
            currentY = args[1];
            buffer.writeln(
              "$pathName.lineTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'l':
          if (args.length >= 2) {
            currentX += args[0];
            currentY += args[1];
            buffer.writeln(
              "$pathName.lineTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'H':
          if (args.isNotEmpty) {
            currentX = args[0];
            buffer.writeln(
              "$pathName.lineTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'h':
          if (args.isNotEmpty) {
            currentX += args[0];
            buffer.writeln(
              "$pathName.lineTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'V':
          if (args.isNotEmpty) {
            currentY = args[0];
            buffer.writeln(
              "$pathName.lineTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'v':
          if (args.isNotEmpty) {
            currentY += args[0];
            buffer.writeln(
              "$pathName.lineTo(size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'C':
          if (args.length >= 6) {
            final x1 = args[0];
            final y1 = args[1];
            final x2 = args[2];
            final y2 = args[3];
            currentX = args[4];
            currentY = args[5];
            buffer.writeln(
              "$pathName.cubicTo(size.width*${_formatDouble(x1 / svgWidth)},size.height*${_formatDouble(y1 / svgHeight)},size.width*${_formatDouble(x2 / svgWidth)},size.height*${_formatDouble(y2 / svgHeight)},size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'c':
          if (args.length >= 6) {
            final x1 = currentX + args[0];
            final y1 = currentY + args[1];
            final x2 = currentX + args[2];
            final y2 = currentY + args[3];
            currentX += args[4];
            currentY += args[5];
            buffer.writeln(
              "$pathName.cubicTo(size.width*${_formatDouble(x1 / svgWidth)},size.height*${_formatDouble(y1 / svgHeight)},size.width*${_formatDouble(x2 / svgWidth)},size.height*${_formatDouble(y2 / svgHeight)},size.width*${_formatDouble(currentX / svgWidth)},size.height*${_formatDouble(currentY / svgHeight)});",
            );
          }
          break;
        case 'Z':
        case 'z':
          buffer.writeln("$pathName.close();");
          break;
      }
    }
  }

  String _colorToString(Color color) {
    // Check for named colors
    if (color.value == 0xFFFF0000) return 'Colors.red';
    if (color.value == 0xFF008000) return 'Colors.green';
    if (color.value == 0xFF0000FF) return 'Colors.blue';
    if (color.value == 0xFF000000) return 'Colors.black';
    if (color.value == 0xFFFFFFFF) return 'Colors.white';
    if (color.value == 0xFFFFFF00) return 'Colors.yellow';
    if (color.value == 0xFFFFA500) return 'Colors.orange';
    if (color.value == 0xFF800080) return 'Colors.purple';
    if (color.value == 0xFFFFC0CB) return 'Colors.pink';
    if (color.value == 0xFF808080) return 'Colors.grey';

    return 'Color(0x${color.value.toRadixString(16).padLeft(8, '0').toUpperCase()})';
  }

  String _formatDouble(double value) {
    // Format to 7 decimal places like the expected output
    final formatted = value.toStringAsFixed(7);
    // Remove trailing zeros
    return formatted
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}
