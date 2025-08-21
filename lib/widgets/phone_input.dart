import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:grocery_shopping_app/utils/constants.dart';
import 'package:grocery_shopping_app/widgets/components.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:provider/provider.dart';

class PhoneInput extends StatefulWidget {
  const PhoneInput({
    super.key,
    required this.phoneInputController,
    required this.setPhoneNo,
    required this.setIsPhoneValid,
    this.enabled = true,
  });

  final TextEditingController phoneInputController;
  final Function setPhoneNo;
  final Function setIsPhoneValid;
  final bool enabled;

  @override
  State<PhoneInput> createState() => _PhoneInputState();
}

class _PhoneInputState extends State<PhoneInput> {
  late final TextEditingController phCtrl;
  final focusNode = FocusNode();

  @override
  void initState() {
    phCtrl = widget.phoneInputController;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      onTapOutside: (event) => focusNode.unfocus(),
      child: InternationalPhoneNumberInput(
        isEnabled: widget.enabled,
        onInputChanged: (value) {
          widget.setPhoneNo(
            '${value.dialCode} ${phCtrl.text.replaceAll(' ', '')}',
          );
        },
        textFieldController: phCtrl,
        initialValue: PhoneNumber(isoCode: 'IN', dialCode: '+91'),
        onInputValidated: (value) => setState(() {
          widget.setIsPhoneValid(value);
        }),
        focusNode: focusNode,
        autoFocus: true,
        autoValidateMode: AutovalidateMode.always,
        inputDecoration: InputDecoration(
          filled: true,
          fillColor: Color(0xffF0E4F2),
          border: OutlineInputBorder(
            borderSide: BorderSide(style: BorderStyle.none),
            borderRadius: BorderRadius.circular(20),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xff847B84)),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        selectorConfig: SelectorConfig(
          selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
          setSelectorButtonAsPrefixIcon: true,
          showFlags: true,
          useEmoji: true,
          leadingPadding: 8,
          trailingSpace: false,
        ),
      ),
    );
  }
}

enum Method { login, signup }

class GetOtpBtn extends StatefulWidget {
  const GetOtpBtn({
    super.key,
    required this.phoneNo,
    required this.setHasSentOtp,
    required this.method,
    this.formValidator,
  });

  final String phoneNo;
  final Function? formValidator;
  final Function setHasSentOtp;
  final Method method;

  @override
  State<GetOtpBtn> createState() => _GetOtpBtnState();
}

class _GetOtpBtnState extends State<GetOtpBtn> {
  @override
  Widget build(BuildContext context) {
    return myButton(
      title: 'Get OTP',
      filled: true,
      onPress: () async {
        final validator = widget.formValidator;
        if (validator != null && validator() == false) {
          return;
        }
        showLoadingIndicator(context);
        try {
          final url = '$baseUrl/auth';
          final data = {'phone': widget.phoneNo};
          final res = widget.method == Method.login
              ? await dio.get('$url/existing', data: data)
              : await dio.post('$url/new', data: data);

          // * Don't try to be over-smart, it's like this for a reason

          String? message = '';
          if (res.statusCode == 200) {
            message = 'OTP has been sent to mobile No.';
            setState(() {
              widget.setHasSentOtp(true);
            });
          } else if (res.statusCode! >= 400) {
            try {
              message = res.data['message'];
              if (message == null) {
                throw Exception('No message Attached With request');
              }
            } on Error catch (e) {
              message = 'couldn\'t Send OTP';
              print(e);
            } on Exception catch (e) {
              message = 'couldn\'t Send OTP';
              print(e);
            }
          }

          if (context.mounted) {
            context.pop(); //? hopefully will remove the loading indicator
            ScaffoldMessenger.of(context).showSnackBar(
              infoSnackbar(message, res.statusCode! >= 400 ? Colors.red : null),
            );
          }
        } on Exception catch (e) {
          print(e);
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(infoSnackbar('Error Sending OTP', Colors.redAccent));
          }
        }
      },
    );
  }
}

void loginAction(BuildContext context, String token) async {
  context.read<AppState>().setPageIndex(0); // Set Home Page
  // Set user
  User? user = await getUser(token);
  print('user id: ${user?.id}');
  if (user != null && context.mounted) {
    print('User token : $token');
    user.token = token;
    context.read<AppState>().setUser(user);
    context.go('/home');
    context.read<AppState>().isar.addUser(user);
    context.read<AppState>().setToken(token);
  }
}

class VerifyOTPBtn extends StatefulWidget {
  const VerifyOTPBtn({
    super.key,
    required this.phone,
    required this.otpCtrl,
    required this.actionAfterVerification,
    this.postData,
    this.hasSentOtp = false,
  });

  final bool hasSentOtp;
  final String phone;
  final TextEditingController otpCtrl;
  final Map<String, dynamic>? postData;
  final Function actionAfterVerification;

  @override
  State<VerifyOTPBtn> createState() => _VerifyOTPBtnState();
}

class _VerifyOTPBtnState extends State<VerifyOTPBtn> {
  @override
  Widget build(BuildContext context) {
    return myButton(
      title: 'Verify OTP',
      filled: true,
      onPress: () async {
        if (widget.otpCtrl.text.isEmpty) return;
        showLoadingIndicator(context);
        try {
          final res = await dio.post(
            '$baseUrl/auth/verify',
            data: {
              'phone': widget.phone,
              'code': widget.otpCtrl.text,
              ...widget.postData ?? {},
            },
          );
          if (res.statusCode == 200) {
            infoSnackbar('OTP Verified');
            final token = res.data['token'];

            if (token == null) {
              infoSnackbar('Error Creating Login Session', Colors.red);
              return;
            }
            if (context.mounted) {
              context.pop(); // ? Should remove loading indicator...
              widget.actionAfterVerification(context, token);
            }
          }
        } on Exception catch (e) {
          print(e);
          if (context.mounted) {
            if (true) {
              ScaffoldMessenger.of(context).showSnackBar(
                infoSnackbar('Unknown Error Occurred', Colors.redAccent),
              );
            } /* else if (){
              ScaffoldMessenger.of(context).showSnackBar(
                infoSnackbar('Error Verifying OTP', Colors.redAccent),
              ); }*/
          }
        }
      },
    );
  }
}
