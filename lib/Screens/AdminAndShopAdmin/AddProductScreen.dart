import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:js_order_website/Screens/LoginUserDetails.dart';
import 'package:js_order_website/config/config.dart';

import '../../controllers/api_controller.dart';
import '../../models/FetchShopModel.dart';
import '../../models/FetchUnitModel.dart';
import '../../provider/provider.dart';
import '../../utilities/functions.dart';
import '../../widgets/CustomDropDownSearch.dart';
import '../../widgets/TextInputField.dart';


class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  bool isLoading = false;
  List attachments_uploaded = [];
  String? selectedCatId;
  String? selectedShopId;
  String? selectedCounterId;
  String? selectedReturnType;

  String? selectedDepartmentId;
  String? selectedSupplierId;

  var editingRowId;

  String? selectedUnit;
  String? selectedBulkUnit;

  // --- DYNAMIC CHANGE: Loading flags for unit Add/Delete API calls ---
  bool isUnitSaving = false;
  bool isUnitDeleting = false;

  // Default layout Mode set to Grid
  bool isGridView = true;

  final nameController = TextEditingController();
  final hindiNameController = TextEditingController();
  final hsnCodeController = TextEditingController();
  final bulkConversionController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final shelfLifeController = TextEditingController();

  static const Color primaryDark = Color(0xff1A2B4C);
  static const Color accentGold = Color(0xffC5A059);
  static const Color borderCol = Color(0xffE2E8F0);
  static const Color successGreen = Color(0xff108548);
  static const Color bgLight = Color(0xffF8FAFC);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(master_Provider).fetchCategory();
      ref.read(master_Provider).fetchSweets();
      ref.read(master_Provider).fetchSuppliers();
      ref.read(master_Provider).fetchDepartment();

      if (LoginUserDetails.isAdmin) {
        ref.read(master_Provider).fetchShop();
      }
      ref.read(master_Provider).fetchCounter();

      ref.read(master_Provider).fetchUnits(unitType: "BASIC");
      ref.read(master_Provider).fetchUnits(unitType: "BULK");
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    hindiNameController.dispose();
    hsnCodeController.dispose();
    bulkConversionController.dispose();
    descController.dispose();
    priceController.dispose();
    shelfLifeController.dispose();
    super.dispose();
  }

  // --- MINOR CHANGE: AlertBox for Admin to add Basic Unit or Bulk Unit ---
  void _showAddUnitDialog() {
    if (!LoginUserDetails.isAdmin && LoginUserDetails.role != 'ADMIN') return;

    String unitType = "BULK"; // "BASIC" or "BULK"
    final TextEditingController newUnitController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // --- DYNAMIC CHANGE: Active unit list is now coming from API (fe_unit) with row_id ---
            final List<FetchUnitModel> activeList = unitType == "BULK"
                ? ref.read(master_Provider).allBulkUnits
                : ref.read(master_Provider).allBasicUnits;

            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: borderCol),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryDark.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.scale_outlined, size: 18, color: primaryDark),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Manage Units",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: primaryDark),
                        ),
                        Text(
                          "Add or remove Basic & Bulk units",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    splashRadius: 18,
                  ),
                ],
              ),
              content: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1, color: borderCol),
                    const SizedBox(height: 14),
                    const Text(
                      "SELECT UNIT TYPE",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: bgLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderCol),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setDialogState(() => unitType = "BULK"),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: unitType == "BULK" ? primaryDark : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  "BULK UNIT",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: unitType == "BULK" ? Colors.white : Colors.blueGrey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: InkWell(
                              onTap: () => setDialogState(() => unitType = "BASIC"),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: unitType == "BASIC" ? primaryDark : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  "BASIC UNIT",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: unitType == "BASIC" ? Colors.white : Colors.blueGrey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "NEW UNIT NAME",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: newUnitController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.characters,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryDark),
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'^\s+')),
                      ],
                      decoration: InputDecoration(
                        hintText: unitType == "BULK" ? "e.g. JAR, PACK" : "e.g. LTR, ML",
                        hintStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.grey),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: borderCol),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: borderCol),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: primaryDark, width: 1.5),
                        ),
                      ),
                    ),
                    // --- MINOR CHANGE: Existing units list with remove button ---
                    const SizedBox(height: 14),
                    const Text(
                      "EXISTING UNITS (TAP × TO REMOVE)",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 8),
                    activeList.isEmpty
                        ? const Text("No units available", style: TextStyle(fontSize: 11, color: Colors.grey))
                        : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: activeList.map((u) {
                        final String unitName = u.unit_name?.toString() ?? "";
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: bgLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: borderCol),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                unitName,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: primaryDark),
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: isUnitDeleting
                                    ? null
                                    : () => _deleteUnitViaApi(
                                  dialogCtx: context,
                                  unit: u,
                                  unitType: unitType,
                                  setDialogState: setDialogState,
                                ),
                                child: const Icon(Icons.close, size: 13, color: Colors.redAccent),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blueGrey,
                    side: const BorderSide(color: borderCol),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("CLOSE", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: successGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isUnitSaving
                      ? null
                      : () => _addUnitViaApi(
                    dialogCtx: context,
                    unitType: unitType,
                    unitName: newUnitController.text.trim().toUpperCase(),
                    setDialogState: setDialogState,
                  ),
                  child: isUnitSaving
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("ADD UNIT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- DYNAMIC CHANGE: Add unit via API (cr_unit) ---
  Future<void> _addUnitViaApi({
    required BuildContext dialogCtx,
    required String unitType,
    required String unitName,
    required StateSetter setDialogState,
  }) async {
    if (unitName.isEmpty) {
      _showToast("Enter unit name!", Colors.redAccent);
      return;
    }

    setState(() => isUnitSaving = true);
    try {
      var res = await ApiController.addUnit(params: {
        "unit_name": unitName,
        "unit_type": unitType,
      });

      if (res != null && res['status'] == 0) {
        await ref.read(master_Provider).fetchUnits(unitType: unitType);

        if (mounted) {
          setState(() {
            if (unitType == "BULK") {
              selectedBulkUnit = unitName;
            } else {
              selectedUnit = unitName;
            }
          });
        }
        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
        _showToast("$unitName added to ${unitType == "BULK" ? "Bulk" : "Basic"} Unit!", Colors.green);
      } else if (res != null) {
        _showToast("${res['msg']}", Colors.redAccent);
        if (dialogCtx.mounted) setDialogState(() {});
      }
    } finally {
      if (mounted) setState(() => isUnitSaving = false);
    }
  }

  Future<void> _deleteUnitViaApi({
    required BuildContext dialogCtx,
    required FetchUnitModel unit,
    required String unitType,
    required StateSetter setDialogState,
  }) async {
    if (isUnitDeleting) return;

    final String unitName = unit.unit_name?.toString() ?? "";

    if (unitType == "BASIC" && ref.read(master_Provider).allBasicUnits.length <= 1) {
      _showToast("At least one Basic Unit is required!", Colors.orangeAccent);
      return;
    }

    setState(() => isUnitDeleting = true);
    try {
      var res = await ApiController.deleteUnit(params: {
        "row_id": unit.row_id?.toString(),
      });

      if (res != null && res['status'] == 0) {
        await ref.read(master_Provider).fetchUnits(unitType: unitType);

        if (mounted) {
          setState(() {
            if (unitType == "BULK") {
              if (selectedBulkUnit == unitName) selectedBulkUnit = null;
            } else {
              if (selectedUnit == unitName) {
                selectedUnit = ref.read(master_Provider).allBasicUnits.isNotEmpty
                    ? ref.read(master_Provider).allBasicUnits.first.unit_name?.toString()
                    : null;
              }
            }
          });
        }
        if (dialogCtx.mounted) setDialogState(() {});
        _showToast("$unitName deleted!", Colors.redAccent);
      } else if (res != null) {
        _showToast("${res['msg']}", Colors.redAccent);
      }
    } finally {
      if (mounted) setState(() => isUnitDeleting = false);
    }
  }

  // --- MINOR CHANGE: Populate form fields when Admin clicks Edit ---
  void _startEditSweet(dynamic item) {
    if (!LoginUserDetails.isAdmin && LoginUserDetails.role != 'ADMIN') return;

    setState(() {
      editingRowId = item.row_id;
      nameController.text = item.sweet_name?.toString() ?? "";
      hindiNameController.text = item.hindi_sweets_name?.toString() ?? "";
      hsnCodeController.text = item.hsn_code?.toString() ?? "";
      bulkConversionController.text = item.bulk_conversion?.toString() ?? "";
      descController.text = (item.description != null && item.description.toString() != "null")
          ? item.description.toString()
          : "";
      priceController.text = item.price?.toString() ?? "";
      shelfLifeController.text = item.shelf_life_days?.toString() ?? "";

      selectedDepartmentId = item.department_id?.toString().isNotEmpty == true ? item.department_id.toString() : null;
      selectedCatId = item.category_id?.toString().isNotEmpty == true ? item.category_id.toString() : null;
      selectedSupplierId = item.supplier_id?.toString().isNotEmpty == true ? item.supplier_id.toString() : null;

      // --- DYNAMIC CHANGE: Units are now coming from the API (fe_unit), so no need to add them to the list ---
      final String itemUnit = (item.unit?.toString().trim().isNotEmpty == true)
          ? item.unit.toString().trim().toUpperCase()
          : "";
      selectedUnit = itemUnit.isEmpty ? null : itemUnit;

      final String itemBulkUnit = item.bulk_unit?.toString().trim().toUpperCase() ?? "";
      selectedBulkUnit = itemBulkUnit.isEmpty ? null : itemBulkUnit;

      final String? itemReturnType = item.return_type?.toString();
      if (itemReturnType != null && ["RETURNABLE", "NON-RETURNABLE", "NONE"].contains(itemReturnType)) {
        selectedReturnType = itemReturnType;
      } else {
        selectedReturnType = null;
      }

      if (item.image_url != null && item.image_url.toString().trim().isNotEmpty) {
        attachments_uploaded = [{"foPa": item.image_url.toString()}];
      } else {
        attachments_uploaded.clear();
      }
    });
  }

  // --- SAVE LOGIC ---
  Future<void> _handleSave() async {
    if (nameController.text.trim().isEmpty) return _showToast("Sweet Name is required!", Colors.redAccent);
    if (selectedCatId == null) return _showToast("Select Category!", Colors.redAccent);
    if (selectedDepartmentId == null) return _showToast("Select Department!", Colors.redAccent);
    if (selectedSupplierId == null) return _showToast("Select Supplier!", Colors.redAccent);
    if (selectedUnit == null || selectedUnit!.isEmpty) return _showToast("Select Basic Unit!", Colors.redAccent);

    final priceStr = priceController.text.trim();
    if (priceStr.isEmpty || double.tryParse(priceStr) == null || double.parse(priceStr) <= 0) {
      return _showToast("Enter valid Price!", Colors.redAccent);
    }

    if (selectedBulkUnit != null && selectedBulkUnit!.isNotEmpty) {
      if (bulkConversionController.text.trim().isEmpty) {
        return _showToast("Bulk Conversion is required when Bulk Unit is selected!", Colors.redAccent);
      }
    }

    final shelfLifeStr = shelfLifeController.text.trim();
    if (shelfLifeStr.isNotEmpty && int.tryParse(shelfLifeStr) == null) {
      return _showToast("Shelf Life must be a number!", Colors.redAccent);
    }

    if (attachments_uploaded.isEmpty) {
      return _showToast("Please upload a product image!", Colors.orangeAccent);
    }

    if (selectedReturnType == null || selectedReturnType!.isEmpty) {
      return _showToast("Please select a Return Type!", Colors.redAccent);
    }

    setState(() => isLoading = true);
    try {
      final productData = {
        if (editingRowId != null) "row_id": editingRowId,
        "sweet_name": nameController.text.trim(),
        "hindi_sweets_name": hindiNameController.text.trim(),
        "hsn_code": hsnCodeController.text.trim(),
        "description": descController.text.trim(),
        "price": priceStr,
        "department_id": selectedDepartmentId,
        "supplier_id": selectedSupplierId,
        "category_id": selectedCatId,
        "shop_id": LoginUserDetails.isAdmin ? selectedShopId : LoginUserDetails.shopId,
        "counter_id": selectedCounterId,
        "shelf_life_days": shelfLifeController.text.trim().isEmpty ? "0" : shelfLifeController.text.trim(),
        "unit": selectedUnit ?? "",
        "bulk_unit": selectedBulkUnit ?? "",
        "Bulk_conversion": bulkConversionController.text.trim(),
        "return_type": selectedReturnType,
        "image_url": attachments_uploaded.isNotEmpty ? attachments_uploaded.first['foPa'] : "",
      };

      var res = await ApiController.addSweets(params: productData);
      if (res != null && res['status'] == 0) {
        _showToast(editingRowId != null ? "Sweet Item Updated Successfully!" : "Sweet Item Saved Successfully!", Colors.green);
        _resetForm();
        ref.read(master_Provider).fetchSweets();
      } else if (res != null && res['status'] == 1) {
        _showToast("${res['msg']}", Colors.red);
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _resetForm() {
    nameController.clear();
    hindiNameController.clear();
    hsnCodeController.clear();
    bulkConversionController.clear();
    descController.clear();
    priceController.clear();
    shelfLifeController.clear();
    attachments_uploaded.clear();
    selectedCatId = null;
    selectedDepartmentId = null;
    selectedSupplierId = null;
    selectedUnit = null;
    selectedBulkUnit = null;
    selectedShopId = null;
    selectedCounterId = null;
    selectedReturnType = null;
    editingRowId = null;
    setState(() {});
  }

  void _showToast(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final masterProv = ref.watch(master_Provider);
    final sweets = masterProv.allSweets ?? [];

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 700;
        bool isTab = constraints.maxWidth >= 700 && constraints.maxWidth < 1100;

        return Scaffold(
          backgroundColor: const Color(0xffF4F7FA),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 12 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader("Sweet Master", sweets.length),
                const SizedBox(height: 20),
                _buildResponsiveForm(isMobile, masterProv),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle("REGISTERED INVENTORY"),
                    // Toggle Grid / List View
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderCol),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.grid_view_rounded, size: 20, color: isGridView ? Colors.blue : Colors.grey),
                            onPressed: () => setState(() => isGridView = true),
                            tooltip: "Grid View",
                          ),
                          Container(width: 1, height: 20, color: borderCol),
                          IconButton(
                            icon: Icon(Icons.format_list_bulleted_rounded, size: 20, color: !isGridView ? Colors.blue : Colors.grey),
                            onPressed: () => setState(() => isGridView = false),
                            tooltip: "List View",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                isGridView
                    ? _buildGridView(sweets, masterProv.loading, isMobile, isTab)
                    : _buildScrollableList(sweets, masterProv.loading, isMobile),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResponsiveForm(bool isMobile, var masterProv) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderCol),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20)],
      ),
      child: isMobile
          ? Column(children: [
        _buildLargeImagePicker(),
        const SizedBox(height: 20),
        _buildFormInputs(isMobile, masterProv),
      ])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildLargeImagePicker(),
        const SizedBox(width: 25),
        Expanded(child: _buildFormInputs(isMobile, masterProv)),
      ]),
    );
  }

  Widget _buildFormInputs(bool isMobile, var masterProv) {
    final List<dynamic> allCategoriesList = masterProv.allCategories ?? [];
    final List<dynamic> allDepartmentsList = masterProv.allDepartments ?? [];

    // --- DYNAMIC CHANGE: Basic & Bulk unit lists are now coming from the API (fe_unit) ---
    List<String> basicItems = (masterProv.allBasicUnits as List<FetchUnitModel>)
        .map((e) => e.unit_name?.toString().trim() ?? "")
        .where((e) => e.isNotEmpty)
        .toList();
    List<String> bulkItems = (masterProv.allBulkUnits as List<FetchUnitModel>)
        .map((e) => e.unit_name?.toString().trim() ?? "")
        .where((e) => e.isNotEmpty)
        .toList();

    // Edit safety: If the product's unit is not in the API list, temporarily add it to the dropdown (otherwise DropdownButton will crash)
    if (selectedUnit != null && selectedUnit!.isNotEmpty && !basicItems.contains(selectedUnit)) {
      basicItems.add(selectedUnit!);
    }
    if (selectedBulkUnit != null && selectedBulkUnit!.isNotEmpty && !bulkItems.contains(selectedBulkUnit)) {
      bulkItems.add(selectedBulkUnit!);
    }

    // --- Dynamic filtering logic for Vice-Versa condition ---
    List<dynamic> filteredCategories = List.from(allCategoriesList);
    List<dynamic> filteredDepartments = List.from(allDepartmentsList);

    // 1. Agar Department selected hai, to sirf us Department ki Categories filter honge
    if (selectedDepartmentId != null) {
      filteredCategories = allCategoriesList.where((cat) {
        return cat.department_id?.toString() == selectedDepartmentId.toString();
      }).toList();
    }

    // 2. Agar Category selected hai aur Department pehle se select nahi tha, to Department list filter hogi
    if (selectedCatId != null && selectedDepartmentId == null) {
      final selectedCategoryObj = allCategoriesList.cast<dynamic?>().firstWhere(
            (cat) => cat?.row_id?.toString() == selectedCatId,
        orElse: () => null,
      );
      if (selectedCategoryObj != null && selectedCategoryObj.department_id != null) {
        filteredDepartments = allDepartmentsList.where((dept) {
          return dept.row_id?.toString() == selectedCategoryObj.department_id.toString();
        }).toList();
      }
    }

    return Column(
      children: [
        _formGrid(isMobile, [
          _box("SWEET NAME", nameController, hint: "Name"),
          _box("HINDI SWEET NAME", hindiNameController, hint: "हिन्दी नाम"),
          _commonDropdown(
            label: "DEPARTMENT",
            items: filteredDepartments,
            itemLabel: (v) => v.department_name ?? "",
            // --- FIXED: Safe type conversion to avoid DDC TypeError ---
            selectedItem: selectedDepartmentId == null
                ? null
                : allDepartmentsList.cast<dynamic?>().firstWhere(
                  (d) => d?.row_id?.toString() == selectedDepartmentId,
              orElse: () => null,
            ),
            onSelected: (v) {
              setState(() {
                selectedDepartmentId = v?.row_id?.toString();
                // Reset category if selected category doesn't match selected department
                if (selectedCatId != null) {
                  final catObj = allCategoriesList.cast<dynamic?>().firstWhere(
                        (c) => c?.row_id?.toString() == selectedCatId,
                    orElse: () => null,
                  );
                  if (catObj != null && catObj.department_id?.toString() != selectedDepartmentId) {
                    selectedCatId = null;
                  }
                }
              });
            },
          ),
          // if(LoginUserDetails.isAdmin)
          // // _commonDropdown("SHOP *", masterProv.allShops ?? [], (v) => v.shop_name, (v) => selectedShopId = v.row_id.toString()),
          //   _commonDropdown(
          //     label: "SHOP *",
          //     items: masterProv.allShops ?? [],
          //     itemLabel: (v) => v.shop_name,
          //     // is logic ko dhyan se dekhein
          //     selectedItem: selectedShopId == null
          //         ? null
          //         : (masterProv.allShops ?? []).cast<FetchShopModel?>().firstWhere(
          //             (s) => s?.row_id.toString() == selectedShopId,
          //         orElse: () => null
          //     ),
          //     onSelected: (val) {
          //       setState(() {
          //         selectedShopId = val?.row_id.toString();
          //         selectedCatId = null;
          //         selectedCounterId = null;
          //       });
          //
          //       if (selectedShopId != null) {
          //         ref.read(master_Provider).fetchCategoryAndCounterAccoridngToShopIdWhenAddSweet(
          //             params: {'shop_id': selectedShopId}
          //         );
          //       }
          //     },
          //   ),



          // _commonDropdown("CATEGORY *", masterProv.allCategories ?? [], (v) => v.category_name, (v) => selectedCatId = v.row_id.toString()),
          _commonDropdown(
            label: "CATEGORY",
            items: filteredCategories,
            itemLabel: (v) => v.category_name ?? "",
            // --- FIXED: Safe type conversion to avoid DDC TypeError ---
            selectedItem: selectedCatId == null
                ? null
                : filteredCategories.cast<dynamic?>().firstWhere(
                  (c) => c?.row_id?.toString() == selectedCatId,
              orElse: () => null,
            ),
            onSelected: (v) {
              setState(() {
                selectedCatId = v?.row_id?.toString();
                if (v != null && v.department_id != null) {
                  selectedDepartmentId = v.department_id.toString();
                }
              });
            },
          ),
          _commonDropdown(
            label: "SUPPLIER",
            items: masterProv.allSuppliers ?? [],
            itemLabel: (v) => v.supplier_name ?? "",
            selectedItem: (masterProv.allSuppliers ?? []).cast<dynamic>().firstWhere(
                  (s) => s.row_id.toString() == selectedSupplierId,
              orElse: () => null,
            ),
            onSelected: (v) => setState(() => selectedSupplierId = v?.row_id.toString()),
          ),
        ]),
        const SizedBox(height: 14),
        _formGrid(isMobile, [
          // --- DYNAMIC CHANGE: Unit lists are now coming from the API (fe_unit) ---
          _simpleDropdown("BASIC UNIT", basicItems, selectedUnit, (v) => setState(() => selectedUnit = v)),
          _simpleDropdown("BULK UNIT", bulkItems, selectedBulkUnit, (v) => setState(() => selectedBulkUnit = v)),
          _box("BULK CONVERSION", bulkConversionController, isNum: true, hint: "e.g. 67"),
        ]),
        const SizedBox(height: 14),
        _formGrid(isMobile, [
          _box("HSN CODE", hsnCodeController, hint: "21069099"),
          _box("SHELF LIFE (days)", shelfLifeController, isNum: true),
          _simpleDropdown("RETURN TYPE", ["RETURNABLE", "NON-RETURNABLE", "NONE"], selectedReturnType, (v) => setState(() => selectedReturnType = v)),
        ]),
        const SizedBox(height: 14),
        _formGrid(isMobile, [
          _box("PRICE (₹)", priceController, isNum: true),
          _box("DESCRIPTION", descController, hint: "Short notes..."),
        ]),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (editingRowId != null) ...[
                TextButton(
                  onPressed: _resetForm,
                  child: const Text("CANCEL", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
              ],
              SizedBox(width: isMobile ? null : 180, height: 45, child: _buildSaveButton()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _formGrid(bool isMobile, List<Widget> children) {
    if (isMobile) return Column(children: children.map((e) => Padding(padding: const EdgeInsets.only(bottom: 12), child: e)).toList());
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: children.map((e) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 12), child: e))).toList());
  }

  Widget _buildLargeImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("IMAGE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
        const SizedBox(height: 8),
        Stack(
          children: [
            InkWell(
              onTap: _pickFile,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(color: bgLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderCol, width: 1.5)),
                child: attachments_uploaded.isEmpty
                    ? const Icon(Icons.add_a_photo_outlined, size: 32, color: Colors.grey)
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    attachments_uploaded.first['foPa'].toString().startsWith('/uploads')
                        ? "$serverUrlMedia${attachments_uploaded.first['foPa']}"
                        : url + attachments_uploaded.first['foPa'].toString(),
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Image.network(
                      url + attachments_uploaded.first['foPa'].toString(),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            if (attachments_uploaded.isNotEmpty)
              Positioned(
                top: 5,
                right: 5,
                child: InkWell(
                  onTap: () => setState(() => attachments_uploaded.clear()),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // --- DEFAULT GRID VIEW ---
  Widget _buildGridView(List sweets, bool loading, bool isMobile, bool isTab) {
    int crossCount = isMobile ? 1 : (isTab ? 2 : 3);

    return Container(
      constraints: const BoxConstraints(minHeight: 300),
      child: Column(
        children: [
          if (loading) const LinearProgressIndicator(minHeight: 2, color: accentGold),
          sweets.isEmpty && !loading
              ? Container(
            height: 250,
            alignment: Alignment.center,
            child: Text("No items found", style: TextStyle(color: Colors.grey[400])),
          )
              : GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sweets.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 165,
            ),
            itemBuilder: (context, index) {
              final item = sweets[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderCol),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8)],
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (item.image_url != null && item.image_url.toString().isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _showImageDialog(item.image_url);
                          });
                        }
                      },
                      child: Hero(
                        tag: "img_${item.row_id}_$index",
                        child: _tableImg(item.image_url, size: 80),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.sweet_name ?? "-",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: primaryDark),
                                ),
                              ),
                              if (LoginUserDetails.isAdmin || LoginUserDetails.role == 'ADMIN') ...[
                                InkWell(
                                  onTap: () => _startEditSweet(item),
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                    child: const Icon(Icons.edit_outlined, size: 15, color: Colors.blue),
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: const Color(0xffFEF3C7), borderRadius: BorderRadius.circular(4)),
                                child: Text("${item.shelf_life_days ?? '0'} D", style: const TextStyle(fontSize: 10, color: Color(0xffB45309), fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          if (item.hindi_sweets_name != null && item.hindi_sweets_name.toString().isNotEmpty)
                          Text(item.hindi_sweets_name.toString(), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              _badge(item.department_name ?? "-", const Color(0xff2563EB), const Color(0xffEFF6FF)),
                              _badge(item.category_name ?? "-", const Color(0xff475569), const Color(0xffF1F5F9)),
                              // --- MINOR CHANGE: Show Bulk Unit & Conversion badge in Grid ---
                              if (item.bulk_unit != null && item.bulk_unit.toString().trim().isNotEmpty)
                                _badge(
                                  "${item.bulk_unit} (${item.bulk_conversion ?? '0'})",
                                  const Color(0xff7C3AED),
                                  const Color(0xffF5F3FF),
                                ),
                            ],
                          ),
                          Text(
                            "Supp: ${item.supplier_name ?? '-'}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("₹${item.price ?? '0'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: successGreen)),
                              Text("Unit: ${item.unit ?? 'KG'}", style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color textCol, Color bgCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bgCol, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(fontSize: 10, color: textCol, fontWeight: FontWeight.w600)),
    );
  }

  // --- LIST VIEW ---
  Widget _buildScrollableList(List sweets, bool loading, bool isMobile) {
    return Container(
      height: 400,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderCol)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            color: bgLight,
            child: Row(
              children: [
                const SizedBox(width: 50, child: Text("IMG", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                const SizedBox(width: 20),
                const Expanded(flex: 3, child: Text("ITEM NAME", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                const Expanded(flex: 2, child: Text("DEPARTMENT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                const Expanded(flex: 2, child: Text("CATEGORY", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                const Expanded(flex: 2, child: Text("SUPPLIER", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                // --- MINOR CHANGE: Added BULK UNIT header in List view ---
                const Expanded(flex: 2, child: Text("BULK UNIT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                const Expanded(flex: 1, child: Text("PRICE", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                const Expanded(flex: 1, child: Text("S.LIFE", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                // --- MINOR CHANGE: Admin-only ACTIONS header in List view ---
                if (LoginUserDetails.isAdmin || LoginUserDetails.role == 'ADMIN')
                  const SizedBox(width: 60, child: Text("ACTIONS", textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
              ],
            ),
          ),
          if (loading) const LinearProgressIndicator(minHeight: 2, color: accentGold),
          Expanded(
            child: sweets.isEmpty && !loading
                ? Center(child: Text("No items found", style: TextStyle(color: Colors.grey[400])))
                : ListView.separated(
              itemCount: sweets.length,
              separatorBuilder: (c, i) => const Divider(height: 1, color: Color(0xffF1F5F9)),
              itemBuilder: (c, i) {
                final item = sweets[i];
                final String bulkText = (item.bulk_unit != null && item.bulk_unit.toString().trim().isNotEmpty)
                    ? "${item.bulk_unit} (${item.bulk_conversion ?? '0'})"
                    : "-";
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 50,
                        child: GestureDetector(
                          onTap: () {
                            if (item.image_url != null && item.image_url != "") {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _showImageDialog(item.image_url);
                              });
                            }
                          },
                          child: Hero(
                            tag: "img_list_${item.row_id}_$i",
                            child: _tableImg(item.image_url, size: 42),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.sweet_name ?? "-", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: primaryDark)),
                            if (item.hindi_sweets_name != null && item.hindi_sweets_name.toString().isNotEmpty)
                              Text(item.hindi_sweets_name.toString(), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Expanded(flex: 2, child: Text(item.department_name ?? "-", style: const TextStyle(fontSize: 12, color: Colors.blueGrey))),
                      Expanded(flex: 2, child: Text(item.category_name ?? "-", style: const TextStyle(fontSize: 12))),
                      Expanded(flex: 2, child: Text(item.supplier_name ?? "-", style: const TextStyle(fontSize: 12, color: Colors.blueGrey))),
                      Expanded(flex: 2, child: Text(bulkText, style: const TextStyle(fontSize: 12, color: primaryDark, fontWeight: FontWeight.w500))),
                      Expanded(flex: 1, child: Text("₹${item.price ?? '0'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: successGreen))),
                      Expanded(flex: 1, child: Text("${item.shelf_life_days ?? '0'} D", style: const TextStyle(fontSize: 12))),
                      if (LoginUserDetails.isAdmin || LoginUserDetails.role == 'ADMIN')
                        SizedBox(
                          width: 60,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () => _startEditSweet(item),
                              borderRadius: BorderRadius.circular(4),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                child: const Icon(Icons.edit_outlined, size: 16, color: Colors.blue),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableImg(String? path, {double size = 42}) {
    final bool hasImage = path != null && path.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffE2E8F0), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: hasImage
            ? Image.network(
          "$serverUrlMedia$path",
          fit: BoxFit.cover,
          errorBuilder: (c, e, s) => const Icon(Icons.fastfood_outlined, size: 18, color: Color(0xff94A3B8)),
        )
            : const Icon(Icons.fastfood_outlined, size: 18, color: Color(0xff94A3B8)),
      ),
    );
  }

  void _showImageDialog(String path) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(onTap: () => Navigator.pop(context), child: Container(color: Colors.transparent)),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Container(
                    constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75, maxWidth: 600),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: InteractiveViewer(child: Image.network("$serverUrlMedia$path", fit: BoxFit.contain)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.cancel, color: Colors.white, size: 38)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(String label, TextEditingController ctrl, {bool isNum = false, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: CustomTextInput(
            hintText: hint ?? label.toLowerCase(),
            controller: ctrl,
            keyboardType: isNum ? TextInputType.number : TextInputType.text,
            inputFormatters: [
              FilteringTextInputFormatter.deny(RegExp(r'^\s+')),
              if (isNum) FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _commonDropdown({
    required String label,
    required List items,
    required String Function(dynamic) itemLabel,
    required Function(dynamic) onSelected,
    dynamic selectedItem,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: CustomDropdownSearch<dynamic>(
            items: items,
            itemLabelBuilder: itemLabel,
            selectedItem: selectedItem,
            compareFn: (i, s) => i.row_id.toString() == s.row_id.toString(),
            onChanged: (val) => onSelected(val),
            hintText: "Select",
          ),
        ),
      ],
    );
  }

  Widget _simpleDropdown(String label, List<String> items, String? currentValue, Function(String?) onSel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xff64748B), letterSpacing: 1)),
        const SizedBox(height: 6),
        Container(
          height: 40,
          padding: const EdgeInsets.only(left: 12, right: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: Colors.white,
              menuMaxHeight: 250,
              isExpanded: true,
              value: currentValue,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              hint: const Text("Select", style: TextStyle(fontSize: 12, color: Colors.grey)),
              items: items
                  .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 12, color: Color(0xff1A2B4C)))))
                  .toList(),
              onChanged: (v) => onSel(v),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : _handleSave,
      // --- MINOR CHANGE: Blue color & UPDATE ITEM text when editing ---
      style: ElevatedButton.styleFrom(
        backgroundColor: editingRowId != null ? Colors.blue : successGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: isLoading
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text(editingRowId != null ? "UPDATE ITEM" : "SAVE ITEM", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildHeader(String title, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // --- MINOR CHANGE: Space between title and Admin Add Unit button ---
      children: [
        Row(
          children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: primaryDark)),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: accentGold.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text("$count ITEMS", style: const TextStyle(color: accentGold, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        // --- MINOR CHANGE: Admin-only Add Basic/Bulk Unit button on top ---
        if (LoginUserDetails.isAdmin || LoginUserDetails.role == 'ADMIN')
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: _showAddUnitDialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderCol),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: primaryDark),
                    SizedBox(width: 6),
                    Text(
                      "Add Unit",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.2));
  }

  Future<void> _pickFile() async {
    var token = await ApiController.getloggedinUserToken();
    var res = await Functions.chooseFileUsingFilePicker(token);
    if (res != null && res['rsp'] != null && res['rsp']['status'] == true) {
      var data = res['rsp']['data']?['filesInfo'];
      if (data != null) {
        attachments_uploaded.clear();
        for (var e in data) {
          attachments_uploaded.add({"foPa": e['foPa'].toString()});
        }
        setState(() {});
      }
    }
  }
}