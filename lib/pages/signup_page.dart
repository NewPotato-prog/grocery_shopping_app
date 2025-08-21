import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/widgets/components.dart';
import 'package:grocery_shopping_app/widgets/phone_input.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  late final TextEditingController _unameCtrl;
  late final TextEditingController _uemailCtrl;
  late final TextEditingController phoneInputController;
  final otpController = TextEditingController();

  String phone = '';
  bool isPhoneValid = false;
  bool hasSentOtp = false;

  final _forumKey = GlobalKey<FormState>();

  @override
  void initState() {
    _uemailCtrl = TextEditingController();
    _unameCtrl = TextEditingController();
    phoneInputController = TextEditingController();

    super.initState();
  }

  @override
  void didChangeDependencies() {
    validateFields();
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _unameCtrl.dispose();
    _uemailCtrl.dispose();
    phoneInputController.dispose();

    super.dispose();
  }

  bool validateFields() {
    final state = _forumKey.currentState;
    if (state == null) return false;

    if (!state.validate() || !isPhoneValid) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(infoSnackbar('Invalid Details!', Colors.red));
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            Text(
              'Sign Up',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),
            Text(
              'create a new account',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                SizedBox(height: 20),
                Form(
                  key: _forumKey,
                  child: Column(
                    spacing: 2,
                    children: [
                      inputEl(
                        controller: _unameCtrl,
                        icon: Icons.person,
                        textHint: 'Username',
                        validateFn: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter Username';
                          }
                          final regex = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{2,15}$');
                          final isValid = regex.hasMatch(value);
                          if (isValid) {
                            return null;
                          } else {
                            return 'Username Should Contain 4-15 alphanumeric characters ';
                          }
                        },
                      ),
                      inputEl(
                        controller: _uemailCtrl,
                        icon: Icons.mail,
                        textHint: 'email',
                        validateFn: (String? value) {
                          if (value == null || value.isEmpty) {
                            return "Enter Your Email";
                          }
                          final isValid = EmailValidator.validate(value);
                          if (isValid) return null;
                          return 'Please enter a valid email';
                        },
                      ),

                      PhoneInput(
                        phoneInputController: phoneInputController,
                        setPhoneNo: (String ph) => setState(() {
                          phone = ph;
                        }),
                        setIsPhoneValid: (bool isValid) => setState(() {
                          isPhoneValid = isValid;
                        }),
                      ),
                      hasSentOtp
                          ? Column(
                              children: [
                                inputEl(
                                  controller: otpController,
                                  icon: Icons.password,
                                  textHint: 'Enter OTP',
                                  password: false,
                                  keyboardTyp:
                                      TextInputType.numberWithOptions(),
                                ),
                                VerifyOTPBtn(
                                  phone: phone,
                                  otpCtrl: otpController,
                                  hasSentOtp: hasSentOtp,
                                  postData: {
                                    'name': _unameCtrl.text,
                                    'email': _uemailCtrl.text,
                                  },
                                  actionAfterVerification: loginAction,
                                ),
                              ],
                            )
                          : GetOtpBtn(
                              method: Method.signup,
                              phoneNo: phone,
                              formValidator: validateFields,
                              setHasSentOtp: (bool hasSent) => setState(() {
                                hasSentOtp = hasSent;
                              }),
                            ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account ?',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: Text(
                        'Login',
                        style: TextStyle(
                          color: Color(0xff9C28B1),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
