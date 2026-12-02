import 'package:collection/collection.dart';
import 'package:minted/internal.dart';
import 'package:minted/minted.dart';
import 'package:minted_constraints/minted_constraints.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart' as phone_numbers;

import 'failures/phone_number_failure.dart';

part 'constants/phone_number_constants.dart';

/// A valid phone number, normalised to [E.164](https://en.wikipedia.org/wiki/E.164) (`+`, calling
/// code, national number) so [value] compares and stores as is.
///
/// Named values: [PhoneNumberConstants].
///
/// {@example /example/minted_contact_example.dart#phone}
extension type const PhoneNumber._(String value) {
  /// Builds a number from its [countryCode] (`44`, no `+`) and its [nationalNumber].
  static ParseOutcome<PhoneNumberFailure, PhoneNumber> fromComponents({
    required String countryCode,
    required Digits nationalNumber,
  }) => parse('+$countryCode${nationalNumber.asString}');

  /// Parses [input], or `null` if it or [region] is invalid. National-format input needs a [region],
  /// ISO 3166-1 alpha-2 like `'GB'`.
  static PhoneNumber? tryParse(String input, {String? region}) =>
      parse(input, region: region).getOrNull();

  /// Parses [input], or the [PhoneNumberFailure] saying why not. [region] works as in [tryParse].
  static ParseOutcome<PhoneNumberFailure, PhoneNumber> parse(String input, {String? region}) {
    // Not the shared country check: it answers a bool, and the engine wants its own enum.
    final upperRegion = region?.toUpperCase();
    final callerCountry = upperRegion == null
        ? null
        : phone_numbers.IsoCode.values.firstWhereOrNull((code) => code.name == upperRegion);
    if (region != null && callerCountry == null) return const ParseFailure(.unknownRegion);

    final phone_numbers.PhoneNumber parsed;
    try {
      parsed = phone_numbers.PhoneNumber.parse(input, callerCountry: callerCountry);
    } on phone_numbers.PhoneNumberException catch (exception) {
      return ParseFailure(_failureForCode(exception.code));
    }

    return !parsed.isValid()
        ? const ParseFailure(.invalid)
        : ParseSuccess(._(parsed.international));
  }

  /// The country calling code, without the `+`, so `44` for the UK.
  String get countryCode => _parsed.countryCode;

  /// The national significant number: the digits after the calling code.
  // Digits only once validated, so never null.
  Digits get nationalNumber => Digits.tryFrom(decimalValues(_parsed.nsn))!;

  /// The number's type (mobile, fixed line, VoIP and so on), or `null` if it matches none. A number
  /// valid as several gives the first in declaration order.
  phone_numbers.PhoneNumberType? get type {
    final parsedPhone = _parsed;

    return phone_numbers.PhoneNumberType.values.firstWhereOrNull(
      (candidate) => parsedPhone.isValid(type: candidate),
    );
  }

  /// The international form, grouped for display: `+33 6 55 57 05 76`. [value] stays compact.
  String get formatted => _parsed.format();

  /// [nationalNumber] grouped the country's way, without the trunk prefix: `(202) 555-0119`.
  // Not .national, which adds the trunk prefix.
  String get formattedNationalNumber => _parsed.format(format: .nsn);

  /// The same as [formattedNationalNumber].
  @Deprecated('Use formattedNationalNumber.')
  String formatNational() => formattedNationalNumber;

  /// A `tel:` URI for this number, `tel:+442079460958`, per [RFC 3966](https://www.rfc-editor.org/rfc/rfc3966).
  Uri get telUri => Uri(scheme: 'tel', path: value);

  phone_numbers.PhoneNumber get _parsed => phone_numbers.PhoneNumber.parse(value);

  // Enumerated, so a new engine code breaks the build rather than quietly mapping to `invalid`.
  static PhoneNumberFailure _failureForCode(phone_numbers.Code code) => switch (code) {
    .notFound => .unknownCountryCallingCode,
    .invalid || .invalidCountryCallingCode || .invalidIsoCode || .inputIsTooLong => .invalid,
  };
}
