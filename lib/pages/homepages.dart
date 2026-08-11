import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:mahwaratelecom/accounting/accounting_base.dart';
import 'package:mahwaratelecom/screens/financial_screen.dart';
import 'package:mahwaratelecom/widgets/custom_text.dart';
import 'package:mahwaratelecom/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mahwaratelecom/controllers/bundle_controller.dart';
import 'package:mahwaratelecom/controllers/confirm_pin_controller.dart';
import 'package:mahwaratelecom/controllers/country_list_controller.dart';
import 'package:mahwaratelecom/controllers/dashboard_controller.dart';
import 'package:mahwaratelecom/controllers/drawer_controller.dart';
import 'package:mahwaratelecom/global_controller/languages_controller.dart';
import 'package:mahwaratelecom/screens/credit_transfer.dart';
import '../controllers/categories_controller.dart';
import '../controllers/company_controller.dart';
import '../controllers/conversation_controller.dart';
import '../controllers/custom_recharge_controller.dart';
import '../global_controller/balance_controller.dart';
import '../global_controller/font_controller.dart';
import '../global_controller/page_controller.dart';
import '../screens/country_selection.dart';
import '../screens/service_screen.dart';
import '../utils/colors.dart';
import '../widgets/bottomsheet.dart';
import 'package:intl/intl.dart';

import '../widgets/menuiconwidget.dart';

class Homepages extends StatefulWidget {
  Homepages({super.key});

  @override
  State<Homepages> createState() => _HomepagesState();
}

class _HomepagesState extends State<Homepages> {
  List mycolor = [
    const Color(0xffF4EBFC),
    Color(0xff7D9AFF).withOpacity(0.14),
    const Color(0xffE9F2ED),
    const Color(0xffFBF5F1),
    const Color(0xffEAFBFB),
    const Color(0xffF7FBEF),
  ];

  final List<String> icons = [
    "assets/icons/sim.png",
    "assets/icons/social-bundles.png",
    "assets/icons/dataplan.png",
    "assets/icons/credit-transfer.png",
    "assets/icons/callsmsplan.png",
  ];

  DashboardController dashboardController = Get.put(DashboardController());
  final bundleController = Get.find<BundleController>();
  final box = GetStorage();
  final confirmPinController = Get.find<ConfirmPinController>();
  final NumberFormat _formatter = NumberFormat('#,##0');
  LanguagesController languagesController = Get.put(LanguagesController());
  MyDrawerController drawerController = Get.put(MyDrawerController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  CountryListController countrylistController = Get.put(
    CountryListController(),
  );
  final categorisListController = Get.find<CategorisListController>();
  final countryListController = Get.find<CountryListController>();
  UserBalanceController userBalanceController = Get.put(
    UserBalanceController(),
  );

  List<Map<String, String>> get items => [
    {
      'name': languagesController.tr("BALANCE"),
      'icon': 'assets/icons/balance2.png',
    },
    {'name': languagesController.tr("DEBIT"), 'icon': 'assets/icons/debit.png'},
    {
      'name': languagesController.tr("PROFIT"),
      'icon': 'assets/icons/profit2.png',
    },
    {
      'name': languagesController.tr("SALE"),
      'icon': 'assets/icons/profit2.png',
    },
    {
      'name': languagesController.tr("COMISSION"),
      'icon': 'assets/icons/profit2.png',
    },
  ];

  final ScrollController scrollController = ScrollController();
  final PageController _pageController = PageController();
  final Mypagecontroller mypagecontroller = Get.find();
  var currentIndex = 0.obs;
  final companyController = Get.find<CompanyController>();
  ConversationController conversationController = Get.put(
    ConversationController(),
  );
  CustomRechargeController customRechargeController = Get.put(
    CustomRechargeController(),
  );

  @override
  void initState() {
    super.initState();
    _checkforUpdate();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFF5F6FA),
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
    companyController.fetchCompany();
    countrylistController.fetchCountryData();
    dashboardController.fetchDashboardData();
    categorisListController.fetchcategories();
  }

  Future<void> _checkforUpdate() async {
    await InAppUpdate.checkForUpdate()
        .then((info) {
          setState(() {
            if (info.updateAvailability == UpdateAvailability.updateAvailable) {
              _update();
            }
          });
        })
        .catchError((error) {
          print(error.toString());
        });
  }

  void _update() async {
    await InAppUpdate.startFlexibleUpdate();
    InAppUpdate.completeFlexibleUpdate()
        .then((_) {})
        .catchError((e) => print(e));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final formattedDate = DateFormat("dd MMM yyyy").format(DateTime.now());

    return Obx(() {
      // ── Loading ──────────────────────────────────────────────────────────────
      if (dashboardController.isLoading.value) {
        return const Scaffold(
          backgroundColor: Color(0xFFF5F6FA),
          body: Center(child: CircularProgressIndicator(color: Colors.grey)),
        );
      }

      // ── Deactivated ──────────────────────────────────────────────────────────
      if (dashboardController.deactiveStatus.value.trim().toLowerCase() ==
          "deactivated") {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dashboardController.deactiveStatus.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dashboardController.deactivateMessage.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                          contentPadding: EdgeInsets.zero,
                          content: ContactDialogBox(),
                        ),
                      ),
                      icon: Image.asset(
                        "assets/icons/whatsapp.png",
                        height: 22,
                        color: Colors.white,
                      ),
                      label: KText(
                        text: languagesController.tr("CONTACTUS"),
                        color: Colors.white,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        contentPadding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        content: LogoutDialogBox(),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        languagesController.tr("LOGOUT"),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => dashboardController.fetchDashboardData(),
                    child: const Icon(Icons.refresh_rounded, size: 35),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      // ── Main ─────────────────────────────────────────────────────────────────
      return SafeArea(
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          body: Column(
            children: [
              // ── Top bar ───────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    // Avatar
                    Obx(() {
                      final url = dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.userInfo
                          ?.profileImageUrl;
                      return Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE6F1FB),
                          image: (url != null && url.isNotEmpty)
                              ? DecorationImage(
                                  image: NetworkImage(url),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: (url == null || url.isEmpty)
                            ? const Icon(
                                Icons.person_rounded,
                                color: Color(0xFF185FA5),
                                size: 24,
                              )
                            : null,
                      );
                    }),
                    const SizedBox(width: 10),
                    // Name
                    Obx(
                      () => dashboardController.isLoading.value
                          ? const SizedBox()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                KText(
                                  text: dashboardController
                                      .alldashboardData
                                      .value
                                      .data!
                                      .userInfo!
                                      .resellerName
                                      .toString(),
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                Visibility(
                                  visible:
                                      dashboardController
                                              .alldashboardData
                                              .value
                                              .data
                                              ?.resellerGroup !=
                                          null &&
                                      dashboardController
                                              .alldashboardData
                                              .value
                                              .data!
                                              .resellerGroup !=
                                          "null",
                                  child: Text(
                                    dashboardController
                                            .alldashboardData
                                            .value
                                            .data
                                            ?.resellerGroup ??
                                        '',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const Spacer(),
                    // Drawer button
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        Get.to(() => AccountingBaseScreen());
                      },

                      child: Icon(
                        Icons.account_balance,
                        color: AppColors.primaryColor,
                        size: 22,
                      ),
                    ),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => CustomFullScreenSheet.show(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 0.5,
                          ),
                        ),
                        child: Center(child: MenuiconWIdget()),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // ── Banner ──────────────────────────────────────────────
                      GestureDetector(
                        onTap: () => companyController.fetchCompany(),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            height: 140,
                            child: Obx(() {
                              final sliderItems =
                                  dashboardController
                                      .alldashboardData
                                      .value
                                      .data!
                                      .advertisementSliders ??
                                  [];
                              if (sliderItems.isEmpty) return const SizedBox();
                              return PageView.builder(
                                controller: _pageController,
                                itemCount: sliderItems.length,
                                onPageChanged: (i) => currentIndex.value = i,
                                itemBuilder: (_, i) => Image.network(
                                  sliderItems[i].adSliderImageUrl ?? "",
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.image_not_supported,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),

                      // Dots
                      const SizedBox(height: 8),
                      Obx(() {
                        final sliderItems =
                            dashboardController
                                .alldashboardData
                                .value
                                .data!
                                .advertisementSliders ??
                            [];
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            sliderItems.length,
                            (i) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: currentIndex.value == i ? 10 : 6,
                              height: currentIndex.value == i ? 10 : 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentIndex.value == i
                                    ? const Color(0xFF185FA5)
                                    : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: 12),

                      // ── Balance card ────────────────────────────────────────
                      GestureDetector(
                        onTap: () => mypagecontroller.changePage(
                          FinancialScreen(),
                          isMainPage: false,
                        ),
                        child: Container(
                          width: screenWidth,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.shade200,
                              width: 0.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              // ── Top row ────────────────────────────────────────────────
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.all(9),
                                      child: Image.asset(
                                        "assets/icons/wallet.png",
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            languagesController.tr(
                                              "FINANCIAL_REPORT",
                                            ),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            formattedDate,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppColors.fontColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Balance amount
                                    Obx(
                                      () =>
                                          dashboardController.isLoading.value ==
                                              false
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  NumberFormat.currency(
                                                    locale: 'en_US',
                                                    symbol: '',
                                                    decimalDigits: 2,
                                                  ).format(
                                                    double.tryParse(
                                                          dashboardController
                                                              .userBalanceController
                                                              .balance
                                                              .toString(),
                                                        ) ??
                                                        0,
                                                  ),
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                Text(
                                                  box.read("currency_code") ??
                                                      '',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors.fontColor,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : const SizedBox(),
                                    ),
                                  ],
                                ),
                              ),

                              // ── Bottom stats row ───────────────────────────────────────
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                  border: Border(
                                    top: BorderSide(
                                      color: Colors.grey.shade200,
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildBottomStat(
                                        label: languagesController.tr(
                                          "BALANCE",
                                        ),
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        showBorder: true,
                                      ),
                                    ),
                                    Expanded(
                                      child: _buildBottomStat(
                                        label: languagesController.tr(
                                          "SEE_ALL",
                                        ),
                                        icon: Icons.arrow_forward_rounded,
                                        showBorder: false,
                                        isAction: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 10),

                      // ── Afghanistan Recharge button ─────────────────────────
                      DefaultButton1(
                        height: 50,
                        buttonName: languagesController.tr(
                          "AFGHANISTAN_RECHARGE",
                        ),
                        onpressed: () {
                          if (countryListController
                              .finalCountryList
                              .isNotEmpty) {
                            var afghanistan = countryListController
                                .finalCountryList
                                .firstWhere(
                                  (c) => c['country_name'] == "Afghanistan",
                                  orElse: () => null,
                                );
                            if (afghanistan != null) {
                              box.write("country_id", "${afghanistan['id']}");
                              box.write("maxlength", "10");
                            }
                          }
                          mypagecontroller.changePage(
                            CreditTransfer(),
                            isMainPage: false,
                          );
                        },
                      ),
                      SizedBox(height: 12),

                      // ── Categories grid ─────────────────────────────────────
                      Obx(
                        () => categorisListController.isLoading.value == false
                            ? GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                      childAspectRatio: 0.9,
                                    ),
                                itemCount: categorisListController
                                    .allcategorieslist
                                    .value
                                    .data!
                                    .servicecategories!
                                    .length,
                                itemBuilder: (context, index) {
                                  final data = categorisListController
                                      .allcategorieslist
                                      .value
                                      .data!
                                      .servicecategories![index];
                                  final color = mycolor[index % mycolor.length];
                                  final icon = icons[index % icons.length];

                                  return GestureDetector(
                                    onTap: () {
                                      box.write("service_category_id", data.id);
                                      if (data.type.toString() == "nonsocial") {
                                        mypagecontroller.changePage(
                                          InternetPack(),
                                          isMainPage: false,
                                        );
                                      } else {
                                        box.write("validity_type", "");
                                        box.write("search_tag", "");
                                        box.write(
                                          "service_category_id",
                                          data.id,
                                        );
                                        box.write("country_id", "");
                                        box.write("company_id", "");
                                        mypagecontroller.changePage(
                                          ServiceScreen(),
                                          isMainPage: false,
                                        );
                                      }
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color(0xFFF5F6FA),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                        horizontal: 8,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Icon bubble
                                          Container(
                                            height: 46,
                                            width: 46,
                                            decoration: BoxDecoration(
                                              color: color,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            padding: const EdgeInsets.all(9),
                                            child:
                                                data.categoryImageUrl
                                                        .toString() ==
                                                    "null"
                                                ? Image.asset(icon)
                                                : Image.network(
                                                    data.categoryImageUrl
                                                        .toString(),
                                                  ),
                                          ),
                                          const SizedBox(height: 10),
                                          // Label
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                            ),
                                            child: Text(
                                              data.categoryName.toString(),
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: const Color(0xFF444444),
                                                fontWeight: FontWeight.w600,
                                                fontSize: screenHeight * 0.014,
                                                fontFamily:
                                                    box
                                                            .read("language")
                                                            .toString() ==
                                                        "Fa"
                                                    ? Get.find<FontController>()
                                                          .currentFont
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          // Accent line
                                          Container(
                                            width: 20,
                                            height: 2,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryColor
                                                  .withValues(alpha: 0.30),
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : const Center(child: CircularProgressIndicator()),
                      ),

                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ── Helper (add inside your State class) ────────────────────────────────

Widget _buildBottomStat({
  required String label,
  required IconData icon,
  required bool showBorder,
  bool isAction = false,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: Border(
        right: showBorder
            ? BorderSide(color: Colors.grey.shade200, width: 0.5)
            : BorderSide.none,
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 14,
          color: isAction ? AppColors.primaryColor : AppColors.fontColor,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isAction ? FontWeight.w600 : FontWeight.w500,
            color: isAction ? AppColors.primaryColor : AppColors.fontColor,
          ),
        ),
      ],
    ),
  );
}
