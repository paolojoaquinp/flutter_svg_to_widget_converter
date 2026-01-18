import '../../domain/repositories/i_converter_repository.dart';
import '../generator/dart_code_generator.dart';
import '../parser/svg_xml_parser.dart';

class ConverterRepositoryImpl implements IConverterRepository {
  final SvgXmlParser _parser = SvgXmlParser();
  final DartCodeGenerator _generator = DartCodeGenerator();

  @override
  Future<String> convertSvgToDart(String svgString, String className) async {
    try {
      final rootNode = _parser.parse(svgString);
      final code = _generator.generate(rootNode, className);
      return code;
    } catch (e) {
      return '// Error converting SVG: $e';
    }
  }
}
