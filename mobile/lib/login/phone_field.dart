import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';

/// Country picker (about one third) beside the phone number (about two thirds).
/// Fixed, small sizes on purpose: the screen should feel calm.
class PhoneField extends StatefulWidget {
  const PhoneField({super.key, this.onChanged});

  final ValueChanged<String>? onChanged;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  Country _country = Country.parse('IN');

  void _pickCountry() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (c) => setState(() => _country = c),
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
      height: 44,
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
              onTap: _pickCountry,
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
                      Text(_country.flagEmoji, style: TextStyle(fontSize: 15)),
                      const SizedBox(width: 4),
                      Text(
                        '+${_country.phoneCode}',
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
              onChanged: widget.onChanged,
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
