import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/widgets/components.dart';
import 'package:grocery_shopping_app/widgets/phone_input.dart';
import 'package:provider/provider.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  User? user;

  @override
  void initState() {
    user = context.read<AppState>().user;
    super.initState();
  }

  Future<int?> getNumOfOrders() async {
    final orders = await getOrders(user?.token ?? '');
    return orders?.orders.length;
  }

  Future<int?> getNumOfFavs() async {
    final favs = await getFavoritesProducts(user?.token ?? '');
    return favs?.items.length;
  }

  Future<Map<String, int?>> getOrdersNFavsCount() async {
    final ordersCount = await getNumOfOrders();
    final favsCount = await getNumOfFavs();

    return {'orders': ordersCount, 'favs': favsCount};
  }

  Widget ordersNFavs() {
    return FutureBuilder(
      future: getOrdersNFavsCount(),
      builder: (context, asyncSnapshot) {
        if (asyncSnapshot.hasData) {
          final nums = asyncSnapshot.data;
          final numOrders = nums?['orders'];
          final numFavs = nums?['favs'];
          return Wrap(
            alignment: WrapAlignment.center,
            children: [
              Card(
                margin: EdgeInsets.all(4),
                child: TextButton.icon(
                  onPressed: () => context.read<AppState>().setPageIndex(3),
                  label: Text('Your Orders : ${numOrders ?? 'N/A'}'),
                  icon: Icon(Icons.shopping_bag),
                  iconAlignment: IconAlignment.start,
                ),
              ),
              Card(
                margin: EdgeInsets.all(4),
                child: TextButton.icon(
                  onPressed: () => context.read<AppState>().setPageIndex(1),
                  label: Text('Your Favorites : ${numFavs ?? 'N/A'}'),
                  icon: Icon(Icons.favorite),
                  iconAlignment: IconAlignment.start,
                ),
              ),
            ],
          );
        }
        return CircularProgressIndicator.adaptive();
      },
    );
  }

  Widget actionBtn(
    Function action,
    String text,
    Icon icon, [
    ButtonStyle? btnStyle,
    Color? txtColor,
  ]) {
    return TextButton.icon(
      onPressed: () => action(),
      label: Text(text, style: TextStyle(color: txtColor ?? Colors.red)),
      style: btnStyle,
      icon: icon,
    );
  }

  Widget actionButtons() {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        actionBtn(
          () => actionLogout(),
          'Logout',
          Icon(Icons.logout, color: Colors.red),
          ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(ThemeColors.secondaryWhite),
            padding: WidgetStatePropertyAll(EdgeInsets.all(8)),
            side: WidgetStatePropertyAll(
              BorderSide(
                color: Colors.red,
                width: 2,
                strokeAlign: BorderSide.strokeAlignOutside,
              ),
            ),
          ),
        ),
        actionBtn(
          () => actionDeleteAcc(),
          'Delete Account',
          Icon(Icons.delete_forever_outlined, color: ThemeColors.primaryWhite),
          ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.red)),
          ThemeColors.primaryWhite,
        ),
      ],
    );
  }

  AlertDialog conformationDialog(String title, String body, String buttonText) {
    return AlertDialog.adaptive(
      title: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      content: Text(body),
      actions: [
        TextButton(child: Text('Cancel'), onPressed: () => context.pop(false)),
        TextButton(
          onPressed: () => context.pop(true),
          child: Text(
            buttonText,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.red),
          ),
        ),
      ],
    );
  }

  void actionLogout() async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => conformationDialog(
        'Confirm Logout',
        'Are you sure you want to Logout from your account?',
        'Logout',
      ),
    );

    if (confirm == true && mounted) {
      showLoadingIndicator(context);
      context.read<AppState>().isar.removeUser(user);
      Provider.of<AppState>(context, listen: false).logout();
      context.pop();
      context.go('/');
    }
  }

  void actionDeleteAcc() async {
    final bool? confirm = await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => conformationDialog(
        'Confirm Account Deletion',
        'Are you sure you want to Delete your account?',
        'Delete',
      ),
    );

    if (confirm == null || confirm == false || !mounted) return;

    await showAdaptiveDialog(
      context: context,
      builder: (context) {
        return VerificationDialog(phoneNo: user?.phone ?? '');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return user == null
        ? Center(child: CircularProgressIndicator.adaptive())
        : Container(
            margin: EdgeInsets.all(4),
            padding: EdgeInsets.all(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Center(
                  child: ClipOval(
                    child: Image.network(
                      user?.pic ?? 'https://httpbin.org/image',
                      height: 85,
                      width: 85,
                      cacheHeight:
                          85 * MediaQuery.of(context).devicePixelRatio.round(),
                      cacheWidth:
                          85 * MediaQuery.of(context).devicePixelRatio.round(),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(5),
                  child: Text(
                    user!.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                Text(user!.email),
                Text(user!.phone),

                ordersNFavs(),

                Flexible(
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 20),
                    child: actionButtons(),
                  ),
                ),
              ],
            ),
          );
  }
}

class VerificationDialog extends StatefulWidget {
  const VerificationDialog({super.key, required this.phoneNo});
  final String phoneNo;

  @override
  State<VerificationDialog> createState() => _VerificationDialogState();
}

class _VerificationDialogState extends State<VerificationDialog> {
  bool hasSentOtp = false;
  String phoneNo = '';
  bool isPhoneValid = false;

  @override
  void initState() {
    phoneNo = widget.phoneNo;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final phoneController = TextEditingController(text: phoneNo.split(' ')[1]);
    final otpController = TextEditingController();

    void verificationAction(BuildContext context, String? token) async {
      print('token : $token');

      // The state of token indicates if the verification is complete
      if (token == null) return;

      showLoadingIndicator(context);

      final isar = context.read<AppState>().isar;

      // Clear local cart
      isar.removeAllFromCart();
      // delete user
      deleteUser(token);

      // Finally logout
      isar.removeUser(context.read<AppState>().user);
      Provider.of<AppState>(context, listen: false).logout();
      context.pop();
      context.go('/');
    }

    return AlertDialog(
      title: Text(
        "Verify Your Mobile",
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhoneInput(
            enabled: false,
            phoneInputController: phoneController,
            setPhoneNo: (phone) => setState(() {
              phoneNo = phone;
            }),
            setIsPhoneValid: (valid) => setState(() {
              isPhoneValid = valid;
            }),
          ),
        ],
      ),
      actions: [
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
                    phone: phoneNo,
                    otpCtrl: otpController,
                    actionAfterVerification: verificationAction,
                  ),
                ],
              )
            : GetOtpBtn(
                phoneNo: phoneNo,
                setHasSentOtp: (sent) => setState(() {
                  hasSentOtp = sent;
                }),
                method: Method.login,
              ),
      ],
    );
  }
}
