abstract class IConverterRepository {
  Future<String> convertSvgToDart(String svgString, String className);
}
