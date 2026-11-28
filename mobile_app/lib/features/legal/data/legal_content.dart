import 'package:darra_app/core/localization/l10n.dart';

class LegalSectionContent {
  const LegalSectionContent({
    required this.id,
    required this.title,
    required this.paragraphs,
    this.bullets = const <String>[],
  });

  final String id;
  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
}

abstract final class LegalContent {
  static const String termsVersion = '1.0';
  static String get effectiveDateLabel => L10n.current.legalEffectiveDate;

  static List<LegalSectionContent> get sections => <LegalSectionContent>[
    LegalSectionContent(
      id: 'about',
      title: L10n.current.legalAboutTitle,
      paragraphs: <String>[
        L10n.current.legalAboutP1,
        L10n.current.legalAboutP2,
      ],
    ),
    LegalSectionContent(
      id: 'training',
      title: L10n.current.legalTrainingTitle,
      paragraphs: <String>[
        L10n.current.legalTrainingP1,
        L10n.current.legalTrainingP2,
      ],
      bullets: <String>[
        L10n.current.legalTrainingB1,
        L10n.current.legalTrainingB2,
        L10n.current.legalTrainingB3,
      ],
    ),
    LegalSectionContent(
      id: 'responsibilities',
      title: L10n.current.legalResponsibilitiesTitle,
      paragraphs: <String>[L10n.current.legalResponsibilitiesP1],
      bullets: <String>[
        L10n.current.legalResponsibilitiesB1,
        L10n.current.legalResponsibilitiesB2,
        L10n.current.legalResponsibilitiesB3,
        L10n.current.legalResponsibilitiesB4,
      ],
    ),
    LegalSectionContent(
      id: 'jam3ete',
      title: L10n.current.legalJam3eteTitle,
      paragraphs: <String>[
        L10n.current.legalJam3eteP1,
        L10n.current.legalJam3eteP2,
      ],
    ),
    LegalSectionContent(
      id: 'rentals',
      title: L10n.current.legalRentalsTitle,
      paragraphs: <String>[
        L10n.current.legalRentalsP1,
        L10n.current.legalRentalsP2,
      ],
    ),
    LegalSectionContent(
      id: 'wallet',
      title: L10n.current.legalWalletTitle,
      paragraphs: <String>[
        L10n.current.legalWalletP1,
        L10n.current.legalWalletP2,
      ],
    ),
    LegalSectionContent(
      id: 'privacy',
      title: L10n.current.legalPrivacyTitle,
      paragraphs: <String>[
        L10n.current.legalPrivacyP1,
        L10n.current.legalPrivacyP2,
        L10n.current.legalPrivacyP3,
      ],
    ),
    LegalSectionContent(
      id: 'account',
      title: L10n.current.legalAccessTitle,
      paragraphs: <String>[
        L10n.current.legalAccessP1,
        L10n.current.legalAccessP2,
      ],
    ),
    LegalSectionContent(
      id: 'acceptance',
      title: L10n.current.legalAcceptanceTitle,
      paragraphs: <String>[
        L10n.current.legalAcceptanceP1,
        L10n.current.legalAcceptanceP2,
        L10n.current.legalAcceptanceP3,
      ],
    ),
  ];
}
