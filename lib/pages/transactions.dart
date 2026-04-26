import 'package:mahwaratelecom/widgets/button.dart';
import 'package:mahwaratelecom/widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mahwaratelecom/controllers/transaction_controller.dart';
import 'package:mahwaratelecom/global_controller/languages_controller.dart';
import 'package:mahwaratelecom/utils/colors.dart';
import 'package:mahwaratelecom/widgets/bottomsheet.dart';
import 'package:mahwaratelecom/widgets/drawer.dart';
import 'package:intl/intl.dart';
import 'package:mahwaratelecom/widgets/menuiconwidget.dart';

import '../controllers/dashboard_controller.dart';
import '../controllers/drawer_controller.dart';
import '../global_controller/font_controller.dart';
import '../global_controller/page_controller.dart';
import '../screens/welcomescreen.dart';

class Transactions extends StatefulWidget {
  Transactions({super.key});

  @override
  State<Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends State<Transactions> {
  final RxString selectedOrderStatus = "".obs;

  final List<Map<String, String>> orderStatus = [
    {"titleKey": "CREDIT", "value": "credit"},
    {"titleKey": "DEBIT", "value": "debit"},
  ];

  final RxString selectedCategoryType = "".obs;

  final List<Map<String, String>> categoryType = [
    {"titleKey": "ADMIN_TO_RESELLER", "value": "admin-reseller"},
    {"titleKey": "RESELLER_TO_ADMIN", "value": "reseller-subreseller"},
  ];
  final RxString selectedPurposeType = "".obs;
  final List<Map<String, String>> purposeType = [
    {"titleKey": "ORDER", "value": "order"},
    {"titleKey": "MONEY_TRANSFER", "value": "money"},
  ];

  final box = GetStorage();

  bool isFilterOpen = false;

  // String defaultValue = "";

  // String secondDropDown = "";

  Rx<DateTime?> startDate = Rx<DateTime?>(null);
  Rx<DateTime?> endDate = Rx<DateTime?>(null);

  Future<void> pickStartDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      startDate.value = picked;
      String formattedDate = DateFormat('yyyy-MM-dd').format(picked);
      print("Selected Start Date: $formattedDate");
      box.write("startdate", "&filter_startdate=$formattedDate");

      // Reset end date if it's before start date
      if (endDate.value != null && endDate.value!.isBefore(picked)) {
        endDate.value = null;
      }
    }
  }

  Future<void> pickEndDate(BuildContext context) async {
    if (startDate.value == null) {
      Get.snackbar(
        languagesController.tr("WARNING"),
        languagesController.tr("SELECT_START_DATE_FIRST"),
      );
      return;
    }

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate.value!,
      firstDate: startDate.value!, // 👈 important
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      endDate.value = picked;
      String formattedDate = DateFormat('yyyy-MM-dd').format(picked);
      print("Selected Start Date: $formattedDate");
      box.write("enddate", "&filter_enddate=$formattedDate");
    }
  }

  final transactionController = Get.find<TransactionController>();
  LanguagesController languagesController = Get.put(LanguagesController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final dashboardController = Get.find<DashboardController>();
  MyDrawerController drawerController = Get.put(MyDrawerController());

  @override
  void initState() {
    super.initState();
    box.write("transactiontype", "");
    box.write("category", "");
    box.write("purpose", "");
    box.write("startdate", "");
    box.write("enddate", "");

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.white, // Status bar background color
        statusBarIconBrightness: Brightness.dark, // For Android
        statusBarBrightness: Brightness.light, // For iOS
      ),
    );
    transactionController.fetchTransactionData();
  }

  final Mypagecontroller mypagecontroller = Get.find();
  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: Container(
        height: screenHeight,
        width: screenWidth,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 15, right: 15, top: 40),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          mypagecontroller.goBack();
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.asset(
                            "assets/icons/backicon.png",
                            height: 40,
                          ),
                        ),
                      ),
                      Spacer(),
                      Obx(
                        () => KText(
                          text: languagesController.tr("TRANSACTIONS"),
                          fontWeight: FontWeight.bold,
                          fontSize: screenWidth * 0.045,
                          color: Colors.black,
                        ),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: () {
                          CustomFullScreenSheet.show(context);
                        },
                        child: MenuiconWIdget(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: Container(
                color: Colors.white,
                child: ListView(
                  padding: EdgeInsets.all(0),
                  children: [
                    // ── Filter toggle button ──────────────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => isFilterOpen = !isFilterOpen),
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.tune_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  languagesController.tr("FILTER_TRANSACTION"),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                isFilterOpen
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── Collapsible filter panel ──────────────────────────────────────────────────
                    Visibility(
                      visible: isFilterOpen,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.fromLTRB(15, 8, 15, 0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 0.5,
                          ),
                        ),
                        child: isFilterOpen
                            ? Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ── Type dropdown ───────────────────────────────
                                    _filterLabel(
                                      languagesController.tr("TYPE"),
                                    ),
                                    const SizedBox(height: 6),
                                    _buildDropdown(
                                      valueObs: selectedOrderStatus,
                                      items: [
                                        DropdownMenuItem<String>(
                                          value: "",
                                          child: KText(
                                            text: languagesController.tr("ALL"),
                                            fontSize: screenWidth * 0.036,
                                          ),
                                        ),
                                        ...orderStatus
                                            .map<DropdownMenuItem<String>>((
                                              data,
                                            ) {
                                              return DropdownMenuItem<String>(
                                                value: data['value'],
                                                child: KText(
                                                  text: languagesController.tr(
                                                    data['titleKey']!,
                                                  ),
                                                  fontSize: screenWidth * 0.036,
                                                ),
                                              );
                                            })
                                            .toList(),
                                      ],
                                      onChanged: (value) {
                                        selectedOrderStatus.value = value ?? "";
                                        box.write(
                                          "transactiontype",
                                          "&filter_transactiontype=$value",
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),

                                    // ── Category dropdown ───────────────────────────
                                    _filterLabel(
                                      languagesController.tr("SELECT_CATEGORY"),
                                    ),
                                    const SizedBox(height: 6),
                                    _buildDropdown(
                                      valueObs: selectedCategoryType,
                                      items: [
                                        DropdownMenuItem<String>(
                                          value: "",
                                          child: KText(
                                            text: languagesController.tr("ALL"),
                                            fontSize: screenWidth * 0.036,
                                          ),
                                        ),
                                        ...categoryType
                                            .map<DropdownMenuItem<String>>((
                                              data,
                                            ) {
                                              return DropdownMenuItem<String>(
                                                value: data['value'],
                                                child: KText(
                                                  text: languagesController.tr(
                                                    data['titleKey']!,
                                                  ),
                                                  fontSize: screenWidth * 0.036,
                                                ),
                                              );
                                            })
                                            .toList(),
                                      ],
                                      onChanged: (value) {
                                        selectedCategoryType.value =
                                            value ?? "";
                                        box.write(
                                          "category",
                                          "&filter_transactioncategory=$value",
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),

                                    // ── Purpose dropdown ────────────────────────────
                                    _filterLabel(
                                      languagesController.tr("SELECT_PURPOSE"),
                                    ),
                                    const SizedBox(height: 6),
                                    _buildDropdown(
                                      valueObs: selectedPurposeType,
                                      items: [
                                        DropdownMenuItem<String>(
                                          value: "",
                                          child: KText(
                                            text: languagesController.tr("ALL"),
                                            fontSize: screenWidth * 0.036,
                                          ),
                                        ),
                                        ...purposeType
                                            .map<DropdownMenuItem<String>>((
                                              data,
                                            ) {
                                              return DropdownMenuItem<String>(
                                                value: data['value'],
                                                child: KText(
                                                  text: languagesController.tr(
                                                    data['titleKey']!,
                                                  ),
                                                  fontSize: screenWidth * 0.036,
                                                ),
                                              );
                                            })
                                            .toList(),
                                      ],
                                      onChanged: (value) {
                                        selectedPurposeType.value = value ?? "";
                                        box.write(
                                          "purpose",
                                          "&filter_transactionpurpose=$value",
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),

                                    // ── Date range ──────────────────────────────────
                                    Row(
                                      children: [
                                        // Start date
                                        Obx(
                                          () => Expanded(
                                            child: _buildDateField(
                                              label: startDate.value == null
                                                  ? languagesController.tr(
                                                      "START_DATE",
                                                    )
                                                  : DateFormat(
                                                      'yyyy/MM/dd',
                                                    ).format(startDate.value!),
                                              onTap: () =>
                                                  pickStartDate(context),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        // End date
                                        Obx(
                                          () => Expanded(
                                            child: _buildDateField(
                                              label: endDate.value == null
                                                  ? languagesController.tr(
                                                      "END_DATE",
                                                    )
                                                  : DateFormat(
                                                      'yyyy/MM/dd',
                                                    ).format(endDate.value!),
                                              onTap: () => pickEndDate(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),

                                    // ── Action buttons ──────────────────────────────
                                    Obx(
                                      () => Row(
                                        children: [
                                          // Apply filter
                                          Expanded(
                                            flex: 5,
                                            child: GestureDetector(
                                              onTap: () => transactionController
                                                  .fetchTransactionData(),
                                              child: Container(
                                                height: 46,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryColor,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Center(
                                                  child: KText(
                                                    text: languagesController
                                                        .tr("APPLY_FILTER"),
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize:
                                                        screenWidth * 0.034,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Remove filter
                                          Expanded(
                                            flex: 4,
                                            child: GestureDetector(
                                              onTap: () {
                                                selectedOrderStatus.value = "";
                                                selectedCategoryType.value = "";
                                                selectedPurposeType.value = "";
                                                startDate.value = null;
                                                endDate.value = null;
                                                box.write(
                                                  "transactiontype",
                                                  "",
                                                );
                                                box.write("category", "");
                                                box.write("purpose", "");
                                                box.write("startdate", "");
                                                box.write("enddate", "");
                                                transactionController
                                                    .fetchTransactionData();
                                              },
                                              child: Container(
                                                height: 46,
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors.grey.shade200,
                                                    width: 0.5,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Center(
                                                  child: KText(
                                                    text: languagesController
                                                        .tr("REMOVE_FILTER"),
                                                    color: Colors.grey.shade600,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize:
                                                        screenWidth * 0.034,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox(),
                      ),
                    ),
                    SizedBox(height: 10),
                    Obx(() {
                      if (transactionController.isLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final transactions = transactionController
                          .alltransactionlist
                          .value
                          .data
                          ?.resellerBalanceTransactions;

                      if (transactions == null || transactions.isEmpty) {
                        return Center(
                          child: Text(
                            languagesController.tr("NO_DATA_FOUND"),

                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        );
                      }

                      // If data exists but you don't want to show a list
                      return const SizedBox();
                    }),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Obx(
                        () => transactionController.isLoading.value == false
                            ? ListView.builder(
                                padding: EdgeInsets.zero,
                                physics: const BouncingScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: transactionController
                                    .alltransactionlist
                                    .value
                                    .data!
                                    .resellerBalanceTransactions
                                    .length,
                                itemBuilder: (context, index) {
                                  final data = transactionController
                                      .alltransactionlist
                                      .value
                                      .data!
                                      .resellerBalanceTransactions[index];

                                  final isDebit =
                                      data.status.toString() == "debit";
                                  final typeColor = isDebit
                                      ? const Color(0xFFE24B4A)
                                      : const Color(0xFF1D9E75);
                                  final typeBg = isDebit
                                      ? const Color(0xFFFEF2F2)
                                      : const Color(0xFFE9F2ED);
                                  final currency =
                                      box.read("currency_code") ?? '';

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.grey.shade200,
                                        width: 0.5,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          // Left color bar
                                          Container(width: 4, color: typeColor),

                                          // Content
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 11,
                                                  ),
                                              child: Row(
                                                children: [
                                                  // Type icon bubble
                                                  Container(
                                                    width: 40,
                                                    height: 40,
                                                    decoration: BoxDecoration(
                                                      color: typeBg,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                    child: Icon(
                                                      isDebit
                                                          ? Icons
                                                                .arrow_upward_rounded
                                                          : Icons
                                                                .arrow_downward_rounded,
                                                      color: typeColor,
                                                      size: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),

                                                  // Name + type pill
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          data
                                                              .reseller!
                                                              .resellerName
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Color(
                                                                  0xFF1A1A2E,
                                                                ),
                                                              ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                        const SizedBox(
                                                          height: 5,
                                                        ),
                                                        Row(
                                                          children: [
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical: 2,
                                                                  ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                    color:
                                                                        typeBg,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          20,
                                                                        ),
                                                                  ),
                                                              child: Obx(
                                                                () => Text(
                                                                  isDebit
                                                                      ? languagesController.tr(
                                                                          "DEBIT",
                                                                        )
                                                                      : languagesController.tr(
                                                                          "CREDIT",
                                                                        ),
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                    color:
                                                                        typeColor,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 6,
                                                            ),
                                                            Text(
                                                              DateFormat(
                                                                "dd MMM yyyy",
                                                              ).format(
                                                                DateTime.parse(
                                                                  data.createdAt
                                                                      .toString(),
                                                                ),
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 10,
                                                                color: Colors
                                                                    .grey
                                                                    .shade400,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // Amount
                                                  Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      RichText(
                                                        text: TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: isDebit
                                                                  ? '- '
                                                                  : '+ ',
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color:
                                                                    typeColor,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text:
                                                                  NumberFormat.currency(
                                                                    locale:
                                                                        'en_US',
                                                                    symbol: '',
                                                                    decimalDigits:
                                                                        2,
                                                                  ).format(
                                                                    double.parse(
                                                                      data.amount
                                                                          .toString(),
                                                                    ),
                                                                  ),
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color:
                                                                    typeColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        currency,
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors
                                                              .grey
                                                              .shade400,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : const SizedBox(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers (add inside your State class) ─────────────────────────────────────

  Widget _filterLabel(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Colors.grey.shade500,
    ),
  );

  Widget _buildDropdown({
    required RxString valueObs,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: Obx(
          () => DropdownButton<String>(
            value: valueObs.value.isEmpty ? null : valueObs.value,
            isExpanded: true,
            hint: KText(text: languagesController.tr("ALL"), fontSize: 14),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.grey.shade400,
            ),
            items: items,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({required String label, required VoidCallback onTap}) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Icon(
              Icons.calendar_month_rounded,
              size: 18,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
