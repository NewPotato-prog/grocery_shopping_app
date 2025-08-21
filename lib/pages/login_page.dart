import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/utils/constants.dart';
import 'package:grocery_shopping_app/widgets/components.dart';
import 'package:grocery_shopping_app/widgets/phone_input.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<StatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController phoneInputController;
  late final TextEditingController otpController;
  String phone = '';
  bool hasSentOtp = false;
  bool isPhoneValid = false;

  @override
  void initState() {
    phoneInputController = TextEditingController();
    otpController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    phoneInputController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                SizedBox(height: 10),
                Text(
                  'Welcome Back',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Verify with OTP to login',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 50),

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
                            keyboardTyp: TextInputType.numberWithOptions(),
                          ),
                          VerifyOTPBtn(
                            postData: {'Phone': phone},
                            phone: phone,
                            otpCtrl: otpController,
                            hasSentOtp: hasSentOtp,
                            actionAfterVerification: loginAction,
                          ),
                        ],
                      )
                    : GetOtpBtn(
                        method: Method.login,
                        phoneNo: phone,
                        formValidator: () => isPhoneValid,
                        setHasSentOtp: (bool hasSent) => setState(() {
                          hasSentOtp = hasSent;
                        }),
                      ),
                // TODO Remove This
                TextButton(
                  onPressed: () async {
                    final res = await dio.get('/auth/token/3');
                    if (res.statusCode == 200 && context.mounted) {
                      loginAction(context, res.data['token']);
                    }
                  },
                  child: Text('Login with test user'),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don\'t have an account ?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/signup'),
                      child: Text(
                        'Sign Up',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: Color(0xff9C28B1),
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
