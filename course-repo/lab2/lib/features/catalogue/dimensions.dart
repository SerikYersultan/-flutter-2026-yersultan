import '../../core/api/json_object.dart';

class Dimensions {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  factory Dimensions.fromJson(Map<String, dynamic> json) =>
      Dimensions.fromObject(JsonObject(json, 'dimensions.'));

  factory Dimensions.fromObject(JsonObject json) => Dimensions(
    width: json.read<num>('width').toDouble(),
    height: json.read<num>('height').toDouble(),
    depth: json.read<num>('depth').toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    'depth': depth,
  };

  Dimensions copyWith({double? width, double? height, double? depth}) =>
      Dimensions(
        width: width ?? this.width,
        height: height ?? this.height,
        depth: depth ?? this.depth,
      );
}
