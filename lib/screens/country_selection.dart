import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inner_shadow/flutter_inner_shadow.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mahwaratelecom/controllers/bundle_controller.dart';
import 'package:mahwaratelecom/controllers/country_list_controller.dart';
import 'package:mahwaratelecom/controllers/dashboard_controller.dart';
import 'package:mahwaratelecom/controllers/drawer_controller.dart';
import 'package:mahwaratelecom/controllers/service_controller.dart';
import 'package:mahwaratelecom/global_controller/languages_controller.dart';
import 'package:mahwaratelecom/models/country_list_model.dart';
import 'package:mahwaratelecom/pages/homepages.dart';
import 'package:mahwaratelecom/widgets/bottomsheet.dart';
import 'package:mahwaratelecom/widgets/drawer.dart';

import '../global_controller/page_controller.dart';
import '../utils/colors.dart';
import '../widgets/menuiconwidget.dart';
import 'recharge_screen.dart';

class InternetPack extends StatefulWidget {
  InternetPack({super.key});

  @override
  State<InternetPack> createState() => _InternetPackState();
}

class _InternetPackState extends State<InternetPack> {
  LanguagesController languagesController = Get.put(LanguagesController());
  CountryListController countrylistController = Get.put(
    CountryListController(),
  );
  BundleController bundleController = Get.put(BundleController());
  ServiceController serviceController = Get.put(ServiceController());
  MyDrawerController drawerController = Get.put(MyDrawerController());
  final box = GetStorage();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final Mypagecontroller mypagecontroller = Get.find();

  int? _pressedIndex;

  final List<Color> _cardColors = [
    const Color(0xFFF4EBFC),
    const Color(0xFFE6F1FB),
    const Color(0xFFE9F2ED),
    const Color(0xFFFBF5F1),
    const Color(0xFFEAFBFB),
    const Color(0xFFF7FBEF),
    const Color(0xFFFFF8E1),
    const Color(0xFFFEF2F2),
  ];

  final List<Color> _borderColors = [
    const Color(0xFFDDD6FE),
    const Color(0xFFB5D4F4),
    const Color(0xFFA5D6B0),
    const Color(0xFFFFD5C2),
    const Color(0xFF9FE1CB),
    const Color(0xFFC0DD97),
    const Color(0xFFFFE082),
    const Color(0xFFFECACA),
  ];

  final List<Color> _textColors = [
    const Color(0xFF7d5fff),
    const Color(0xFF185FA5),
    const Color(0xFF1D9E75),
    const Color(0xFF8E5B42),
    const Color(0xFF0F6E56),
    const Color(0xFF3B6D11),
    const Color(0xFFB8860B),
    const Color(0xFFE24B4A),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFF5F6FA),
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      key: scaffoldKey,
      body: SafeArea(
        child: Column(
          children: [
            // ── App bar ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => mypagecontroller.goBack(),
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
                      child: Image.asset(
                        "assets/icons/backicon.png",
                        height: 20,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Obx(
                    () => Text(
                      languagesController.tr("COUNTRY_SELECTION"),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: screenWidth * 0.042,
                        color: const Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  const Spacer(),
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
            const SizedBox(height: 14),

            // ── Grid ─────────────────────────────────────────────────
            Expanded(
              child: Obx(
                () => countrylistController.isLoading.value == false
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(
                              () => Text(
                                languagesController.tr("BOOKING_FOR"),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: GridView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const BouncingScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                      childAspectRatio: 1.5,
                                    ),
                                itemCount: countrylistController
                                    .finalCountryList
                                    .length,
                                itemBuilder: (context, index) {
                                  final Country data = countrylistController
                                      .finalCountryList[index];

                                  return GestureDetector(
                                    onTap: () {
                                      final Country selectedCountry =
                                          countrylistController
                                              .finalCountryList[index];

                                      final bool enableOperatorLookup =
                                          selectedCountry.enableOperatorLookup;

                                      box.write(
                                        "country_id",
                                        selectedCountry.id,
                                      );

                                      box.write(
                                        "countryName",
                                        selectedCountry.countryName ?? "",
                                      );

                                      box.write(
                                        "maxlength",
                                        selectedCountry.phoneNumberLength ?? "",
                                      );

                                      // গুরুত্বপূর্ণ: lookup value storage-এও save করছি
                                      box.write(
                                        "enable_operator_lookup",
                                        enableOperatorLookup,
                                      );

                                      box.write("validity_type", "");
                                      box.write("company_id", "");
                                      box.write("search_tag", "");

                                      serviceController.reserveDigit.clear();
                                      bundleController.resetBundles();

                                      print(
                                        "Selected country: ${selectedCountry.countryName}",
                                      );
                                      print(
                                        "Selected lookup value: $enableOperatorLookup",
                                      );
                                      print(
                                        "Stored lookup value: ${box.read("enable_operator_lookup")}",
                                      );

                                      mypagecontroller.changePage(
                                        RechargeScreen(
                                          enableOperatorLookup:
                                              enableOperatorLookup,
                                        ),
                                        isMainPage: false,
                                      );
                                    },
                                    child: InnerShadow(
                                      shadows: [
                                        Shadow(
                                          color: AppColors.primaryColor
                                              .withOpacity(0.3),
                                          blurRadius: 5,
                                          offset: const Offset(3, 0),
                                        ),
                                        Shadow(
                                          color: AppColors.primaryColor
                                              .withOpacity(0.3),
                                          blurRadius: 5,
                                          offset: const Offset(0, -3),
                                        ),
                                      ],
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.secondaryColor,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CircleAvatar(
                                                radius: 30,
                                                backgroundColor: Colors.grey,
                                                backgroundImage: NetworkImage(
                                                  data.countryFlagImageUrl ??
                                                      "",
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                data.countryName ?? "",
                                                style: TextStyle(
                                                  color: AppColors.primaryColor,
                                                  fontSize:
                                                      screenHeight * 0.020,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
