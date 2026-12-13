import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';

/// Country picker (about one third) beside the phone number (about two thirds).
/// Fixed, small sizes on purpose: the screen should feel calm.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.onChanged,
  });

  final TextEditingController controller;
  final Country country;
  final ValueChanged<Country> onCountryChanged;
  final ValueChanged<String>? onChanged;

  void _pickCountry(BuildContext context) {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: onCountryChanged,
      countryListTheme: CountryListThemeData(
        backgroundColor: AppColors.base,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        textStyle: TextStyle(fontSize: 15, color: AppColors.forest),
        searchTextStyle: TextStyle(fontSize: 14, color: AppColors.forest),
        inputDecoration: InputDecoration(
          hintText: 'Search',
          hintStyle: TextStyle(
            fontSize: 13,
            color: AppColors.forest.withValues(alpha: .5),
          ),
          filled: true,
          fillColor: Colors.white.withValues(alpha: .55),
          contentPadding: EdgeInsets.symmetric(horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.forest.withValues(alpha: .28),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.forest.withValues(alpha: .28),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.forest),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final line = AppColors.forest.withValues(alpha: .2);

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.forest.withValues(alpha: .28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: InkWell(
              onTap: () => _pickCountry(context),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: line)),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(country.flagEmoji, style: TextStyle(fontSize: 15)),
                      const SizedBox(width: 4),
                      Text(
                        '+${country.phoneCode}',
                        style: TextStyle(fontSize: 15, color: AppColors.forest),
                      ),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 18,
                        color: AppColors.forest.withValues(alpha: .7),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              cursorColor: AppColors.forest,
              style: const TextStyle(fontSize: 15, color: AppColors.forest),
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 14),
                hintText: 'Phone number',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: AppColors.forest.withValues(alpha: .5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
