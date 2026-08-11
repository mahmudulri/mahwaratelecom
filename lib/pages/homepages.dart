import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:mahwaratelecom/accounting/accounting_base.dart';
import 'package:mahwaratelecom/controllers/notifications_controller.dart';
import 'package:mahwaratelecom/models/country_list_model.dart';
import 'package:mahwaratelecom/pages/notification_details_page.dart';
import 'package:mahwaratelecom/screens/all_notifications_page.dart';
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
  NotificationController notificationController = Get.put(
    NotificationController(),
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
    notificationController.fetchData();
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
                    Obx(() {
                      final unreadCount =
                          notificationController.unreadlength.value;

                      return GestureDetector(
                        onTap: () {
                          showNotificationPopup(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Icon(
                                Icons.notifications_outlined,
                                color: Colors.black,
                                size: 29,
                              ),

                              if (unreadCount > 0)
                                Positioned(
                                  right: -7,
                                  top: -7,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 19,
                                      minHeight: 19,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      unreadCount > 99
                                          ? '99+'
                                          : unreadCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),

                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        Get.to(() => AccountingBaseScreen());
                      },

                      child: Icon(
                        Icons.account_balance,
                        color: AppColors.primaryColor,
                        size: 25,
                      ),
                    ),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => CustomFullScreenSheet.show(context),
                      child: Container(
                        width: 35,
                        height: 35,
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
                          Country? afghanistan;

                          if (countryListController
                              .finalCountryList
                              .isNotEmpty) {
                            try {
                              afghanistan = countryListController
                                  .finalCountryList
                                  .firstWhere(
                                    (country) =>
                                        country.countryName
                                            ?.trim()
                                            .toLowerCase() ==
                                        "afghanistan",
                                  );
                            } catch (e) {
                              afghanistan = null;
                            }

                            if (afghanistan != null) {
                              print(
                                "The ID for Afghanistan is: ${afghanistan.id}",
                              );

                              box.write("country_id", afghanistan.id);

                              box.write(
                                "countryName",
                                afghanistan.countryName ?? "Afghanistan",
                              );

                              box.write(
                                "maxlength",
                                afghanistan.phoneNumberLength ?? "10",
                              );

                              box.write(
                                "enable_operator_lookup",
                                afghanistan.enableOperatorLookup,
                              );

                              box.write("validity_type", "");
                              box.write("company_id", "");
                              box.write("search_tag", "");
                            } else {
                              print(
                                "Afghanistan not found in the country list.",
                              );
                            }
                          } else {
                            print("Country list is empty.");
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

  void showNotificationPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (context) {
        return Dialog(
          alignment: Alignment.topRight,
          insetPadding: const EdgeInsets.only(
            top: 70,
            right: 15,
            left: 25,
            bottom: 30,
          ),
          backgroundColor: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width,
            constraints: const BoxConstraints(maxHeight: 480),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Obx(() {
              final isLoading = notificationController.isLoading.value;

              final notifications =
                  notificationController
                      .allnotificationlist
                      .value
                      .data
                      ?.notifications ??
                  [];

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
                    child: Row(
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.primaryColor,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            languagesController.tr("NOTIFICATIONS"),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Get.back();
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(height: 1, thickness: 1, color: Colors.grey.shade200),

                  if (isLoading)
                    const SizedBox(
                      height: 250,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (notifications.isEmpty)
                    SizedBox(
                      height: 250,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 55,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            languagesController.tr("NO_NOTIFICATIONS"),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,

                        // Popup-এ শুধু latest 10 notifications দেখাবে
                        itemCount: notifications.length > 10
                            ? 10
                            : notifications.length,

                        separatorBuilder: (context, index) {
                          return Divider(
                            height: 1,
                            thickness: 1,
                            indent: 70,
                            color: Colors.grey.shade200,
                          );
                        },

                        itemBuilder: (context, index) {
                          final notification = notifications[index];

                          return InkWell(
                            onTap: () async {
                              Get.back();

                              await Get.to(
                                () => NotificationDetailsPage(
                                  notification: notification,
                                ),
                              );

                              await notificationController.fetchData();
                            },
                            child: Container(
                              color: notification.isRead == false
                                  ? AppColors.primaryColor.withOpacity(0.05)
                                  : Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 13,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        height: 43,
                                        width: 43,
                                        decoration: BoxDecoration(
                                          color: notification.isRead == false
                                              ? AppColors.primaryColor
                                                    .withOpacity(0.13)
                                              : Colors.grey.shade100,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.notifications_rounded,
                                          size: 21,
                                          color: notification.isRead == false
                                              ? AppColors.primaryColor
                                              : Colors.grey,
                                        ),
                                      ),

                                      if (notification.isRead == false)
                                        Positioned(
                                          right: 1,
                                          top: 1,
                                          child: Container(
                                            height: 9,
                                            width: 9,
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          notification.title ?? "",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight:
                                                notification.isRead == false
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          notification.message ?? "",
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            height: 1.4,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          notification.createdAt == null
                                              ? ""
                                              : DateFormat(
                                                  "dd MMM yyyy, hh:mm a",
                                                ).format(
                                                  notification.createdAt!
                                                      .toLocal(),
                                                ),
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  Divider(height: 1, thickness: 1, color: Colors.grey.shade200),

                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () async {
                          Get.back();

                          await Get.to(() => const AllNotificationsPage());

                          await notificationController.fetchData();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          languagesController.tr("VIEW_ALL"),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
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
