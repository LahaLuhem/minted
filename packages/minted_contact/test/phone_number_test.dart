import 'package:checks/checks.dart';
import 'package:minted/minted.dart';
import 'package:minted_constraints/minted_constraints.dart';
import 'package:minted_contact/minted_contact.dart';

import '../../../test/support/bdd.dart';

const namedNumbers = <PhoneNumber>{PhoneNumberConstants.exampleUs, PhoneNumberConstants.exampleGb};

void main() {
  feature('PhoneNumber', () {
    scenarioOutline<({String input, String? region, String? canonical})>(
      'PhoneNumber.tryParse resolves valid numbers to E.164 and rejects the rest',
      examples: {
        'international form, no region needed': (
          input: '+33 655 5705 76',
          region: null,
          canonical: '+33655570576',
        ),
        'national form with a region': (
          input: '0 655 5705 76',
          region: 'FR',
          canonical: '+33655570576',
        ),
        'national form without a region': (input: '0 655 5705 76', region: null, canonical: null),
        'an unknown region': (input: '0 655 5705 76', region: 'XX', canonical: null),
        'not a number at all': (input: 'not-a-number', region: null, canonical: null),
        'empty': (input: '', region: null, canonical: null),
      },
      outline: (example) {
        final parsedPhone = PhoneNumber.tryParse(example.input, region: example.region);

        check(parsedPhone?.value).equals(example.canonical);
      },
    );

    scenario('international and national forms of the same number are equal', () {
      check(PhoneNumber.tryParse('+33 655 5705 76')!)
          .equals(PhoneNumber.tryParse('0 655 5705 76', region: 'FR')!);
    });

    scenario('a phone number exposes its country calling code and national number', () {
      final parsedPhone = PhoneNumber.tryParse('+33 655 5705 76')!;

      check(parsedPhone.countryCode).equals('33');
      check(parsedPhone.nationalNumber.length).equals(9);
      check(parsedPhone.nationalNumber.first).equals(DigitConstants.d6);
      check(parsedPhone.nationalNumber.asString).equals('655570576');
    });

    scenario('a French mobile is classified as mobile', () {
      check(PhoneNumber.tryParse('+33 655 5705 76')!.type).equals(PhoneNumberType.mobile);
    });

    scenario('a phone number builds a tel: URI', () {
      check(PhoneNumberConstants.exampleUs.telUri.toString()).equals('tel:+12015550123');
    });

    scenarioOutline<({String input, String? region, PhoneNumberFailure failure})>(
      'parse reports which check the input failed',
      examples: {
        'a region hint that is not an ISO code': (
          input: '0655570576',
          region: 'ZZ',
          failure: PhoneNumberFailure.unknownRegion,
        ),
        'text with no digits at all': (
          input: 'not-a-number',
          region: null,
          failure: PhoneNumberFailure.invalid,
        ),
        'national format with no region to resolve it': (
          input: '0655570576',
          region: null,
          failure: PhoneNumberFailure.unknownCountryCallingCode,
        ),
        'an unassigned calling code': (
          input: '+99912345678',
          region: null,
          failure: PhoneNumberFailure.unknownCountryCallingCode,
        ),
        'a known country but too few digits': (
          input: '+44123',
          region: null,
          failure: PhoneNumberFailure.invalid,
        ),
        'letters where the region is known': (
          input: 'abcdef',
          region: 'GB',
          failure: PhoneNumberFailure.invalid,
        ),
      },
      outline: (example) =>
          check(PhoneNumber.parse(example.input, region: example.region).reasonOrNull)
              .equals(example.failure),
    );

    scenario('an unknown region is distinguished from an unparseable number', () {
      check(PhoneNumber.parse('0655570576', region: 'ZZ').reasonOrNull?.message)
          .equals('the region hint is not an ISO 3166-1 alpha-2 code');
    });

    scenario('parse reports the failure rather than throwing', () {
      check(PhoneNumber.parse('not-a-number'))
          .equals(const ParseFailure(PhoneNumberFailure.invalid));
      check(PhoneNumber.parse('+33 655 5705 76').isSuccess).isTrue;
    });

    scenario('tryParse yields null for invalid input', () {
      check(PhoneNumber.tryParse('not-a-number')).isNull;
      check(PhoneNumber.tryParse('+33 655 5705 76')?.value).equals('+33655570576');
    });

    scenario('fromComponents assembles the E.164 form from calling code and number', () {
      check(
        PhoneNumber.fromComponents(
          countryCode: '33',
          nationalNumber: Digits.tryFrom([6, 5, 5, 5, 7, 0, 5, 7, 6])!,
        ).getOrThrow().value,
      ).equals('+33655570576');
    });

    scenario('fromComponents reports a failure on an invalid number, and never throws', () {
      check(
        PhoneNumber.fromComponents(
          countryCode: '33',
          nationalNumber: Digits.tryFrom([1])!,
        ).reasonOrNull,
      ).equals(PhoneNumberFailure.invalid);
    });

    scenario('the region hint is case-insensitive', () {
      check(PhoneNumber.tryParse('0 655 5705 76', region: 'fr')?.value).equals('+33655570576');
    });

    scenario('type finds a non-mobile classification', () {
      check(PhoneNumber.tryParse('+33 1 42 68 53 00')!.type).equals(PhoneNumberType.fixedLine);
    });

    // Digits, not strings: upstream regroups numbers in patch releases.
    scenarioOutline<String>(
      'formattedNationalNumber groups the national number, with no trunk prefix',
      examples: {
        'France drops its 0': '+33 6 55 57 05 76',
        'Russia drops its 8': '+7 912 345-67-89',
        'Hungary drops its 06': '+36 20 123 4567',
        'the US has none to drop': '+1 201-555-0123',
        "Italy's leading 0 is part of the number": '+39 02 1234 5678',
      },
      outline: (input) {
        final parsedPhone = PhoneNumber.tryParse(input)!;
        final nationalDigits = parsedPhone.nationalNumber.asString;
        final formattedNational = parsedPhone.formattedNationalNumber;

        check(formattedNational.replaceAll(RegExp(r'\D'), '')).equals(nationalDigits);
        check(formattedNational.length).isGreaterThan(nationalDigits.length);
      },
    );

    // Argentina writes its mobile 9 as 15 nationally, so gluing the parts together gets it wrong.
    scenario('formatted shows the same number as value, grouped for display', () {
      final parsedPhone = PhoneNumber.tryParse('+54 9 11 2345-6789')!;

      check(parsedPhone.formatted.replaceAll(RegExp(r'[^+\d]'), '')).equals(parsedPhone.value);
      check(parsedPhone.formatted.length).isGreaterThan(parsedPhone.value.length);
    });

    scenario('getOrThrow throws MintedFormatError for invalid parts', () {
      check(
            () => PhoneNumber.fromComponents(
              countryCode: '33',
              nationalNumber: Digits.tryFrom([1])!,
            ).getOrThrow(),
          )
          .throws<MintedFormatError>()
          .has('failure', (error) => error.failure)
          .equals(PhoneNumberFailure.invalid);
    });

    scenario('every named constant parses back to itself', () {
      for (final number in namedNumbers) {
        check(
          PhoneNumber.tryParse(number.value)?.value,
          because: 'named constant $number',
        ).equals(number.value);
      }
    });
  });
}
