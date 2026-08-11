// reference design

import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mahwaratelecom/utils/colors.dart';
import 'package:mahwaratelecom/utils/strings.dart';
import 'package:mahwaratelecom/widgets/authtextfield.dart';
import 'package:mahwaratelecom/widgets/custom_text.dart';
import 'package:mahwaratelecom/widgets/socialbuttonbox.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/dashboard_controller.dart';
import '../controllers/sign_in_controller.dart';

import '../global_controller/languages_controller.dart';
import '../widgets/bottomsheet.dart';
import '../widgets/button.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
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

  final box = GetStorage();
  LanguagesController languagesController = Get.put(LanguagesController());
  final signInController = Get.find<SignInController>();
  final dashboardController = Get.find<DashboardController>();

  Future<bool> showExitPopup() async {
    if (Platform.isAndroid) {
      SystemChannels.platform.invokeMethod('SystemNavigator.pop');
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: showExitPopup,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFF5F6FA),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Container(
                width: screenWidth,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.shade200, width: 0.5),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Logo ────────────────────────────────────────────────
                    Center(
                      child: Container(
                        height: 72,
                        width: 72,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Image.asset(
                            "assets/icons/logo.png",
                            height: 42,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // ── Header + Language ────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            KText(
                              text: languagesController.tr("LOGIN"),
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                            const SizedBox(height: 3),
                            KText(
                              text: languagesController.tr(
                                "PLEASE_ENTER_YOUR_INFORMATION",
                              ),
                              color: AppColors.fontColor,
                              fontSize: 13,
                            ),
                          ],
                        ),

                        // Language button
                        GestureDetector(
                          onTap: () => _showLanguageDialog(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F6FA),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Obx(
                                  () => KText(
                                    text: languagesController.selectedlan.value,
                                    color: const Color(0xFF185FA5),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.language_rounded,
                                  size: 16,
                                  color: Color(0xFF185FA5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // ── Username ─────────────────────────────────────────────
                    _buildFieldLabel(languagesController.tr("USERNAME")),
                    const SizedBox(height: 6),
                    Authtextfield(
                      hinttext: languagesController.tr("USERNAME"),
                      controller: signInController.usernameController,
                    ),
                    const SizedBox(height: 10),

                    // ── Password ─────────────────────────────────────────────
                    _buildFieldLabel(languagesController.tr("PASSWORD")),
                    const SizedBox(height: 6),
                    Authtextfield(
                      hinttext: languagesController.tr("PASSWORD"),
                      controller: signInController.passwordController,
                    ),
                    const SizedBox(height: 8),

                    // ── Forgot password ──────────────────────────────────────
                    Row(
                      children: [
                        KText(
                          text: languagesController.tr("FORGOT_YOUR_PASSWORD"),
                          color: AppColors.fontColor,
                          fontSize: 12,
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => whatsapp(),
                          child: KText(
                            text: languagesController.tr("PASSWORD_RECOVERY"),
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // ── Login button ─────────────────────────────────────────
                    Obx(
                      () => DefaultButton1(
                        buttonName: signInController.isLoading.value == false
                            ? languagesController.tr("LOGIN")
                            : languagesController.tr("PLEASE_WAIT"),
                        height: 52,
                        onpressed: () async {
                          if (signInController.usernameController.text
                                  .trim()
                                  .isEmpty ||
                              signInController.passwordController.text
                                  .trim()
                                  .isEmpty) {
                            Get.snackbar("Oops!", "Fill the text fields");
                            return;
                          }
                          await signInController.signIn();
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KText(
                          text: languagesController.tr("NOT_HAVE_AN_ACCOUNT"),
                          color: AppColors.fontColor,
                          fontSize: 12,
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            Get.to(() => SignUpScreen());
                          },
                          child: KText(
                            text: languagesController.tr("REGISTER_NOW"),
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // ── Divider ──────────────────────────────────────────────
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            color: Color(0xFFE5E5EF),
                            thickness: 0.5,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: KText(
                            text: languagesController.tr("FIND_US_ON"),
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            color: Color(0xFFE5E5EF),
                            thickness: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Social icons ─────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSocialButton(
                          child: const Icon(
                            FontAwesomeIcons.whatsapp,
                            size: 22,
                            color: Color(0xFF555566),
                          ),
                          onTap: () => whatsapp(),
                        ),
                        const SizedBox(width: 24),
                        _buildSocialButton(
                          child: Image.asset(
                            "assets/icons/social-media.png",
                            height: 24,
                          ),
                          onTap: () => showSocialPopup(context),
                        ),
                        const SizedBox(width: 24),
                        _buildSocialButton(
                          child: const Icon(
                            FontAwesomeIcons.phone,
                            size: 18,
                            color: Color(0xFF555566),
                          ),
                          onTap: () => _makePhoneCall(AppString.phoneNUmber),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Widget _buildFieldLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Color(0xFF8A8A9A),
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _buildSocialButton({
    required Widget child,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6FA),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 0.5),
        ),
        child: Center(child: child),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          languagesController.tr("LANGUAGES"),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: SizedBox(
          height: 350,
          width: MediaQuery.of(context).size.width,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: languagesController.alllanguagedata.length,
            itemBuilder: (context, index) {
              final data = languagesController.alllanguagedata[index];
              return GestureDetector(
                onTap: () {
                  final languageName = data["name"].toString();
                  final matched = languagesController.alllanguagedata
                      .firstWhere(
                        (lang) => lang["name"] == languageName,
                        orElse: () => {"isoCode": "en", "direction": "ltr"},
                      );
                  final languageISO = matched["isoCode"]!;
                  final languageDirection = matched["direction"]!;

                  languagesController.changeLanguage(languageName);
                  box.write("language", languageName);
                  box.write("direction", languageDirection);

                  Locale locale;
                  switch (languageISO) {
                    case "fa":
                      locale = const Locale("fa", "IR");
                      break;
                    case "ar":
                      locale = const Locale("ar", "AE");
                      break;
                    case "ps":
                      locale = const Locale("ps", "AF");
                      break;
                    case "tr":
                      locale = const Locale("tr", "TR");
                      break;
                    case "bn":
                      locale = const Locale("bn", "BD");
                      break;
                    case "en":
                    default:
                      locale = const Locale("en", "US");
                  }

                  setState(() {
                    EasyLocalization.of(context)!.setLocale(locale);
                  });
                  Navigator.pop(context);
                  debugPrint(
                    "🌐 Language: $languageName ($languageISO), dir: $languageDirection",
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6FA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200, width: 0.5),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    data["fullname"].toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Future<void> _makePhoneCall(String number) async {
  final Uri url = Uri(scheme: 'tel', path: number);
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  } else {
    throw 'Could not launch $url';
  }
}
