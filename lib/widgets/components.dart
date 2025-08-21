import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/theme.dart';

Widget inputEl({
  required TextEditingController controller,
  required IconData icon,
  required String textHint,
  Function? validateFn,
  bool? focused,
  bool? password,
  TextInputType? keyboardTyp,
  Function? onChange,
}) {
  return Padding(
    padding: const EdgeInsets.all(5.0),
    child: TextFormField(
      keyboardType: keyboardTyp,
      validator: (value) {
        if (validateFn == null) return null;
        final validator = validateFn(value);
        return validator;
      },
      controller: controller,
      onChanged: (value) => onChange == null ? null : onChange(value),
      autofocus: focused ?? false,
      obscureText: password ?? false,
      decoration: InputDecoration(
        filled: true,
        fillColor: Color(0xffF0E4F2),
        prefixIcon: Icon(icon, size: 16),
        prefixIconColor: Color(0xff847B84),
        hintText: textHint,
        hintStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xff847B84),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            // strokeAlign: BorderSide.strokeAlignOutside,
            // color: Color(0xffF0E4F2),
            style: BorderStyle.none,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xff847B84)),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
    ),
  );
}

Widget myButton({
  required String title,
  bool filled = false,
  VoidCallback? onPress,
}) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: FractionallySizedBox(
      widthFactor: 1,
      child: TextButton(
        onPressed: onPress,
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(10)),
          backgroundColor: WidgetStatePropertyAll(
            filled ? Color(0xff9C28B1) : Color(0xffF0E4F2),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: filled ? Color(0xffF0E4F2) : Color(0xff9C28B1),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

SnackBar infoSnackbar(String message, [Color? txtColor]) {
  return SnackBar(
    duration: Duration(milliseconds: 1400),
    behavior: SnackBarBehavior.floating,
    content: Center(
      child: Text(
        message,
        style: TextStyle(color: txtColor ?? ThemeColors.primaryGreen),
      ),
    ),
    backgroundColor: ThemeColors.primaryWhite,
  );
}

Future showLoadingIndicator(context) {
  return showDialog(
    barrierDismissible: false,
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: AspectRatio(
        aspectRatio: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 30, minHeight: 10),
          child: CircularProgressIndicator(),
        ),
      ),
    ),
  );
}
