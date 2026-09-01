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
  static const String effectiveDateLabel = 'August 4, 2026';

  static const List<LegalSectionContent> sections = <LegalSectionContent>[
    LegalSectionContent(
      id: 'about',
      title: '1. About DARRA',
      paragraphs: <String>[
        'These Terms and Conditions govern the use of DARRA, '
            'a training application for simulated Jam3ete activities '
            'and rental payment tracking.',
        'DARRA is a training ledger and workflow platform. It is not '
            'a bank, payment processor, licensed financial institution, '
            'or legal electronic-signature service.',
      ],
    ),
    LegalSectionContent(
      id: 'training',
      title: '2. Training Scope and Simulated Activity',
      paragraphs: <String>[
        'All users, balances, cards, payments, deductions, credits, '
            'transfers, associations, properties, and contracts in this '
            'version are synthetic or simulated.',
        'No real money is processed and no real financial transaction '
            'is completed through DARRA.',
      ],
      bullets: <String>[
        'Do not enter real payment-card or banking information.',
        'Do not enter a real PIN, CVV, CVC, or security code.',
        'Do not treat simulated balances as real funds.',
      ],
    ),
    LegalSectionContent(
      id: 'responsibilities',
      title: '3. User Responsibilities',
      paragraphs: <String>[
        'You are responsible for keeping your account credentials '
            'private and for using the training application only for '
            'its intended learning and demonstration purposes.',
      ],
      bullets: <String>[
        'Provide appropriate training information.',
        'Use only accounts and records you are authorized to access.',
        'Communicate respectfully with other training users.',
        'Report unexpected behavior to the training administrator.',
      ],
    ),
    LegalSectionContent(
      id: 'jam3ete',
      title: '4. Jam3ete',
      paragraphs: <String>[
        'Jam3ete features simulate rotating savings associations. '
            'Memberships, shares, receiving turns, contributions, '
            'deductions, and transfers are training records only.',
        'Joining, approval, withdrawal, and payment statuses follow '
            'the approved DARRA training workflows and do not create '
            'real financial obligations.',
      ],
    ),
    LegalSectionContent(
      id: 'rentals',
      title: '5. Rentals',
      paragraphs: <String>[
        'The Rentals module simulates contract creation, approval, '
            'payment schedules, and payment tracking.',
        'A contract or approval recorded in this training application '
            'does not replace a legally signed lease and does not '
            'process real rent payments.',
      ],
    ),
    LegalSectionContent(
      id: 'wallet',
      title: '6. Mock Wallet and Payment Card',
      paragraphs: <String>[
        'The DARRA wallet and payment card are simulated features. '
            'Displayed balances, card numbers, deductions, credits, '
            'and transfers have no real financial value.',
        'DARRA must never request or store a real card security code, '
            'PIN, CVV, or CVC.',
      ],
    ),
    LegalSectionContent(
      id: 'privacy',
      title: '7. Privacy and Data Use',
      paragraphs: <String>[
        'Training profile information may include your displayed name, '
            'username, mobile number, email address, and activity '
            'metadata required to demonstrate DARRA workflows.',
        'This information is used to operate and test the training '
            'experience. The training build must not be used to store '
            'sensitive real-world banking or identity-security data.',
        'Production privacy, retention, security, and compliance '
            'commitments require separate approval before any '
            'production deployment.',
      ],
    ),
    LegalSectionContent(
      id: 'account',
      title: '8. Account Access',
      paragraphs: <String>[
        'Access may be restricted when an account is inactive, a '
            'session expires, or the user does not have permission '
            'to open a specific record.',
        'You must not attempt to access another user’s protected '
            'training information without authorization.',
      ],
    ),
    LegalSectionContent(
      id: 'acceptance',
      title: '9. Acceptance and Future Changes',
      paragraphs: <String>[
        'By selecting I Accept and Continue, you confirm that you have '
            'read and accepted the current version of these training '
            'Terms and Conditions.',
        'The accepted terms version and acceptance time are recorded '
            'by DARRA for authenticated account workflows.',
        'A later material update may require you to review and accept a '
            'new version before continuing to use DARRA.',
      ],
    ),
  ];
}
