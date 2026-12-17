dynamic _cleanFetchNum(dynamic val, {String fallback = ""}) {
  if (val == null) return fallback;
  final str = val.toString().trim();
  if (str.isEmpty || str.toLowerCase() == "null") return fallback;
  final num? parsed = num.tryParse(str);
  if (parsed == null) return str;
  if (parsed % 1 == 0) return parsed.toInt().toString();
  return parsed.toString().replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
}

class FetchSweetsModel {
  var row_id;
  var sweet_name;
  var unit;
  var price;
  var shelf_life_days;
  var description;
  var image_url;
  var category_id;
  var category_name;
  var department_id;
  var department_name;
  var is_active;
  var cr_on;
  var up_on;
  var shop_id;
  var shop_name;
  var counter_name;
  var counter_id;
  var supplier_id;
  var supplier_name;
  var bulk_unit;
  var bulk_conversion;
  var hindi_sweets_name;
  var hsn_code;
  var return_type;

  FetchSweetsModel({
    this.row_id,
    this.sweet_name,
    this.unit,
    this.price,
    this.shelf_life_days,
    this.description,
    this.image_url,
    this.category_id,
    this.category_name,
    this.department_id,
    this.department_name,
    this.is_active,
    this.cr_on,
    this.up_on,
    this.shop_id,
    this.shop_name,
    this.counter_name,
    this.counter_id,
    this.supplier_name,
    this.supplier_id,
    this.bulk_unit,
    this.bulk_conversion,
    this.hindi_sweets_name,
    this.hsn_code,
    this.return_type,
  });

  factory FetchSweetsModel.fromJson(Map<String, dynamic> json) {
    return FetchSweetsModel(
      row_id: json['row_id'] ?? "",
      sweet_name: json['sweet_name'] ?? "",
      unit: json['unit'] ?? "",
      // --- MINOR CHANGE: Removed trailing .00 / .000 when parsing price ---
      price: _cleanFetchNum(json['price'], fallback: "0"),
      shelf_life_days: json['shelf_life_days'] ?? 0,
      description: json['description'] ?? "",
      image_url: json['image_url'] ?? "",
      category_id: json['category_id'] ?? "",
      category_name: json['category_name'] ?? "",
      department_id: json['department_id'] ?? "",
      department_name: json['department_name'] ?? "",
      is_active: json['is_active'],
      cr_on: json['cr_on'] ?? "",
      up_on: json['up_on'] ?? "",
      shop_name: json['shop_name'] ?? "",
      shop_id: json['shop_id'] ?? "",
      counter_name: json['counter_name'] ?? "",
      counter_id: json['counter_id'] ?? "",
      supplier_name: json['supplier_name'] ?? "-",
      supplier_id: json['supplier_id'] ?? "",
      bulk_unit: json['bulk_unit'] ?? "",
      // --- MINOR CHANGE: Removed trailing .000 when parsing bulk_conversion ---
      bulk_conversion: _cleanFetchNum(json['bulk_conversion']),
      hindi_sweets_name: json['hindi_sweets_name'] ?? "",
      hsn_code: json['hsn_code'] ?? "",
      return_type: json['return_type'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'row_id': row_id,
      'sweet_name': sweet_name,
      'unit': unit,
      'price': price,
      'shelf_life_days': shelf_life_days,
      'description': description,
      'image_url': image_url,
      'category_id': category_id,
      'category_name': category_name,
      'department_id': department_id,
      'department_name': department_name,
      'is_active': is_active,
      'cr_on': cr_on,
      'up_on': up_on,
      'shop_name': shop_name,
      'shop_id': shop_id,
      'counter_name': counter_name,
      'counter_id': counter_id,
      'supplier_id': supplier_id,
      'supplier_name': supplier_name,
      'bulk_unit': bulk_unit,
      'bulk_conversion': bulk_conversion,
      'hindi_sweets_name': hindi_sweets_name,
      'hsn_code': hsn_code,
      'return_type': return_type,
    };
  }
}