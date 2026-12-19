class FetchUnitModel {
  var row_id;
  var unit_name;
  var unit_type;
  var cr_on;

  FetchUnitModel({this.row_id, this.unit_name, this.unit_type, this.cr_on});

  factory FetchUnitModel.fromJson(Map<String, dynamic> json) {
    return FetchUnitModel(
      row_id: json['row_id'] ?? "",
      unit_name: json['unit_name'] ?? "",
      unit_type: json['unit_type'] ?? "",
      cr_on: json['cr_on'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'row_id': row_id,
      'unit_name': unit_name,
      'unit_type': unit_type,
      'cr_on': cr_on,
    };
  }
}