import 'package:biz_homecare_technician/utils/common_image_loader.dart';
import 'package:biz_homecare_technician/utils/constants.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/commonWidgets/common_text_field.dart';
import '../../utils/common_widgets.dart';
import '../../utils/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late AppLocalizations lang;
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    lang = AppLocalizations.of(context)!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar(context, 'Edit Profile'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Stack(
              children: [

                const  CommonImageLoader(imageSource: profile, fit: BoxFit.fill,height: 120,width: 120),
                Positioned(bottom: -12,right: -12,child: CommonImageLoader(imageSource: icCamera))
              ],
            ),
            const SizedBox(height: 16),
            CommonTextField(
              label: lang.fullName,
              hint: 'John Doe',
              prefixIcon: icAccount,
              controller: nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Name is required";
                }
                return null;
              },
            ),
            CommonTextField(
              label: lang.email,
              hint: 'Email',
              prefixIcon: icEmail,
              controller: emailController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Email is required";
                }
                return null;
              },
            ),

            CommonTextField(
              enabled: false,
              label: lang.mobileNumber,
              hint: 'Mobile Number',
              prefixIcon: icPhone,
              controller: mobileController,
            ),

            const SizedBox(height: 24),

            primaryButton(label: 'Save Changes', () {}),
          ],
        ),
      ),
    );
  }
}
