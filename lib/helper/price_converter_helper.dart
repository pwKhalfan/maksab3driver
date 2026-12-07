import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:get/get.dart';

class PriceConverterHelper {
  /// Used only when the config has not loaded or lacks `digit_after_decimal_point`.
  /// 3 matches the Omani Rial (1 OMR = 1000 baisa), so amounts are never cut short.
  static const int _fallbackDecimalDigits = 3;

  /// The number of money decimals, taken from the backend config (`digit_after_decimal_point`).
  static int get decimalDigits {
    final int? digits = Get.isRegistered<SplashController>()
        ? Get.find<SplashController>().configModel?.digitAfterDecimalPoint : null;
    return (digits != null && digits >= 0 && digits <= 20) ? digits : _fallbackDecimalDigits;
  }

  /// Formats a money value for sending to the API or prefilling an input, with no symbol or grouping.
  static String toFixedAmount(double amount) => amount.toStringAsFixed(decimalDigits);

  /// True when [text] is a partial or complete number with no more decimals than [decimalDigits].
  static bool isValidAmountInput(String text) {
    final int digits = decimalDigits;
    return RegExp(digits > 0 ? '^\\d*\\.?\\d{0,$digits}\$' : r'^\d*$').hasMatch(text);
  }

  static String convertPrice(double? price, {double? discount, String? discountType, int? asFixed}) {
    if(discount != null && discountType != null){
      if(discountType == 'amount') {
        price = price! - discount;
      }else if(discountType == 'percent') {
        price = price! - ((discount / 100) * price);
      }
    }
    return '${Get.find<SplashController>().configModel!.currencySymbol} '
        '${price!.toStringAsFixed(asFixed ?? decimalDigits)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  static double convertWithDiscount(double price, double discount, String discountType) {
    if(discountType == 'amount') {
      price = price - discount;
    }else if(discountType == 'percent') {
      price = price - ((discount / 100) * price);
    }
    return price;
  }

  static double calculation(double amount, double discount, String type, int quantity) {
    double calculatedAmount = 0;
    if(type == 'amount') {
      calculatedAmount = discount * quantity;
    }else if(type == 'percent') {
      calculatedAmount = (discount / 100) * (amount * quantity);
    }
    return calculatedAmount;
  }

  static String percentageCalculation(String price, String discount, String discountType) {
    return '$discount${discountType == 'percent' ? '%' : Get.find<SplashController>().configModel!.currencySymbol} OFF';
  }
}