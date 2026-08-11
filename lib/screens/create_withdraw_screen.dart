import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mahwaratelecom/global_controller/page_controller.dart';
import 'package:mahwaratelecom/widgets/bottomsheet.dart';
import 'package:mahwaratelecom/widgets/button_one.dart';
import 'package:mahwaratelecom/widgets/custom_text.dart';
import 'package:mahwaratelecom/widgets/menuiconwidget.dart';

import '../controllers/create_withdraw_controller.dart';
import '../global_controller/font_controller.dart';
import '../global_controller/languages_controller.dart';
import '../widgets/authtextfield.dart';

class CreateWithdrawScreen extends StatelessWidget {
  CreateWithdrawScreen({super.key});

  final LanguagesController languagesController = Get.put(
    LanguagesController(),
  );

  final CreateWithdrawController createWithdrawController = Get.put(
    CreateWithdrawController(),
  );

  final Mypagecontroller mypagecontroller = Get.find();

  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ListView(
            children: [
              /// ================= HEADER
              Row(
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
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        "assets/icons/backicon.png",
                        height: 40,
                      ),
                    ),
                  ),

                  const Spacer(),

                  Obx(
                    () => KText(
                      text: languagesController.tr("CREATE_NEW_WITHDRAW"),
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.045,
                      color: Colors.black,
                    ),
                  ),

                  const Spacer(),

                  GestureDetector(
                    onTap: () {
                      CustomFullScreenSheet.show(context);
                    },
                    child: MenuiconWIdget(),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              /// ================= MAIN CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.045),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ================= AMOUNT
                    _buildField(
                      title: languagesController.tr("AMOUNT"),
                      controller: createWithdrawController.amountController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= ACCOUNT NAME
                    _buildField(
                      title: languagesController.tr("ACCOUNT_NAME"),
                      controller:
                          createWithdrawController.accountNameController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= ACCOUNT NUMBER
                    _buildField(
                      title: languagesController.tr("ACCOUNT_NUMBER"),
                      controller:
                          createWithdrawController.accountNumberController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= BANK NAME
                    _buildField(
                      title: languagesController.tr("BANK_NAME"),
                      controller: createWithdrawController.bankNameController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= NOTES
                    _buildField(
                      title: languagesController.tr("NOTES"),
                      controller: createWithdrawController.notesController,
                      screenHeight: screenHeight,
                      bottomSpace: 6,
                    ),

                    const SizedBox(height: 18),

                    /// ================= DIVIDER
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade200,
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            languagesController.tr("BANK_DETAILS"),
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: screenHeight * 0.019,
                              fontWeight: FontWeight.w600,
                              fontFamily:
                                  box.read("language").toString() == "Fa"
                                  ? Get.find<FontController>().currentFont
                                  : null,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade200,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// ================= BANK DETAIL NAME
                    _buildField(
                      title: languagesController.tr("BANK_NAME"),
                      controller:
                          createWithdrawController.bankDetailNameController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= ACCOUNT HOLDER
                    _buildField(
                      title: languagesController.tr("ACCOUNT_HOLDER_NAME"),
                      controller:
                          createWithdrawController.bankHolderNameController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= BANK ACCOUNT NUMBER
                    _buildField(
                      title: languagesController.tr("ACCOUNT_NUMBER"),
                      controller:
                          createWithdrawController.bankAccountNumberController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= IBAN
                    _buildField(
                      title: languagesController.tr("IBAN"),
                      controller: createWithdrawController.ibanController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= BRANCH
                    _buildField(
                      title: languagesController.tr("BRANCH"),
                      controller: createWithdrawController.branchController,
                      screenHeight: screenHeight,
                    ),

                    /// ================= SWIFT CODE
                    _buildField(
                      title: languagesController.tr("SWIFT_CODE"),
                      controller: createWithdrawController.swiftCodeController,
                      screenHeight: screenHeight,
                      bottomSpace: 0,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// ================= SUBMIT BUTTON
              Obx(
                () => DefaultButton(
                  buttonName: createWithdrawController.isLoading.value == false
                      ? languagesController.tr("CREATE_NOW")
                      : languagesController.tr("PLEASE_WAIT"),
                  mycolor: Colors.green,
                  onpressed: createWithdrawController.isLoading.value
                      ? null
                      : () {
                          createWithdrawController.createBankWithdraw();
                        },
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  /// =========================================================
  /// FIELD
  /// =========================================================
  Widget _buildField({
    required String title,
    required TextEditingController controller,
    required double screenHeight,
    double bottomSpace = 14,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: screenHeight * 0.018,
              fontWeight: FontWeight.w500,
              fontFamily: box.read("language").toString() == "Fa"
                  ? Get.find<FontController>().currentFont
                  : null,
            ),
          ),

          const SizedBox(height: 6),

          Authtextfield(controller: controller, hinttext: ""),
        ],
      ),
    );
  }
}
