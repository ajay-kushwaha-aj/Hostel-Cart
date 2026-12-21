import 'package:material_ui/material_ui.dart';

class LegalDocumentSection {
  const LegalDocumentSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({
    required this.title,
    required this.version,
    required this.sections,
    super.key,
  });

  final String title;
  final String version;
  final List<LegalDocumentSection> sections;

  factory LegalDocumentScreen.privacyPolicy() {
    return const LegalDocumentScreen(
      title: 'Privacy Policy (DPDP Act)',
      version: '1.0-draft',
      sections: [
        LegalDocumentSection(
          heading: '1. Scope & Role',
          body: 'HostelCart is a collaborative group-shopping coordination tool aligned with the Digital Personal Data Protection Act, 2023 (DPDP Act, India). We do not operate a wallet, escrow, or payment gateway, and never collect UPI PINs, OTPs, bank credentials, or Aadhaar.',
        ),
        LegalDocumentSection(
          heading: '2. Personal Data We Collect',
          body: 'We collect only minimal data needed to run the app: Firebase UID, display name, email address, optional user-entered hostel/community label, group & aggregate contribution totals (integer paise), private item records (only when added by you), consent timestamps, support tickets, and optional FCM tokens/crash diagnostics.',
        ),
        LegalDocumentSection(
          heading: '3. Purpose & Consent (DPDP Act)',
          body: 'Data is processed based on your free, informed, specific consent for account sign-in, group coordination, exact integer-paise splits, Private Cart Mode enforcement, privacy-safe notifications, support/grievance handling, and app security.',
        ),
        LegalDocumentSection(
          heading: '4. Private Cart Mode & Limitations',
          body: 'When Private Cart Mode is ON, peers and the group creator see only your aggregate contribution — never product names, quantities, item count, links, or notes. Product details are never placed in notifications, public invite pages, or analytics. When an order is placed manually in a third-party retailer app, that retailer and delivery partner may see the ordered items.',
        ),
        LegalDocumentSection(
          heading: '5. Checkout Coordinator Consent',
          body: 'A Checkout Coordinator can access hidden items only after you grant explicit, order-specific consent for that exact group in a checkout state. You may withdraw consent before checkout proceeds.',
        ),
        LegalDocumentSection(
          heading: '6. Service Providers & Sharing',
          body: 'We never sell personal data or shopping behavior. We use Google Firebase / Google Cloud (Auth, Firestore, Functions, Storage, FCM, App Check, Crashlytics, Analytics) strictly as processors to run HostelCart.',
        ),
        LegalDocumentSection(
          heading: '7. Retention & Account Deletion',
          body: 'Expired invite tokens and old notifications are purged on short schedules. You may request account deletion inside Profile → Account Deletion Request or via the public website (/delete-account). Profile data is deleted or anonymized subject to legal retention obligations.',
        ),
        LegalDocumentSection(
          heading: '8. Your Rights & Grievance Redressal',
          body: 'Under the DPDP Act 2023 you have rights to access, correction, erasure, consent withdrawal, grievance redressal, and nomination. Contact privacy@YOURDOMAIN or Grievance Officer at grievance@YOURDOMAIN. (Draft — requires India-qualified legal review prior to public launch.)',
        ),
      ],
    );
  }

  factory LegalDocumentScreen.terms() {
    return const LegalDocumentScreen(
      title: 'Terms & Conditions',
      version: '1.0-draft',
      sections: [
        LegalDocumentSection(
          heading: '1. Nature of Service',
          body: 'HostelCart is a coordination utility for hostel residents, students, and local communities. It does not sell products, place automatic retailer orders, guarantee stock/pricing, hold user funds, or represent Zepto, Blinkit, Swiggy Instamart, Flipkart Minutes, or Amazon.',
        ),
        LegalDocumentSection(
          heading: '2. Account & Community Labels',
          body: 'Keep your credentials secure. Community/hostel names are user-entered labels unless explicitly verified by an admin. Never enter OTPs, passwords, UPI PINs, or bank details inside notes or support tickets.',
        ),
        LegalDocumentSection(
          heading: '3. Group Orders & User-Entered Prices',
          body: 'Participants are responsible for the accuracy of item names, quantities, and unit prices. Calculations use exact integer paise based on entered values and do not verify live retailer pricing.',
        ),
        LegalDocumentSection(
          heading: '4. Planning Target vs. Retailer Checkout',
          body: 'The minimum Target is a user-configured planning target, not a retailer guarantee. Final minimum order value, fees, taxes, discounts, and availability are determined solely by the third-party retailer app.',
        ),
        LegalDocumentSection(
          heading: '5. Peer-to-Peer Payments',
          body: 'No wallet or escrow exists in MVP. Payment statuses (Self-Reported / Acknowledged) track coordination only. Settlements happen directly between participants outside HostelCart.',
        ),
        LegalDocumentSection(
          heading: '6. Private Cart Mode & Fair Conduct',
          body: 'Users must respect Private Cart Mode and never attempt to bypass permissions, scrape invite tokens, harass participants, or submit fake payment claims.',
        ),
        LegalDocumentSection(
          heading: '7. Cancellations, Refunds & Third-Party Trademarks',
          body: 'Retailer cancellation and refund policies govern orders placed on retailer platforms. All retailer names and logos belong to their respective owners and are used descriptively.',
        ),
        LegalDocumentSection(
          heading: '8. Suspension, Liability & Contact',
          body: 'Accounts violating these terms may be suspended with an audited reason. Service is provided "as is". Final limitation of liability and governing law clauses require India-qualified legal counsel review prior to launch. Support: support@YOURDOMAIN · Grievance: grievance@YOURDOMAIN.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colors.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: colors.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Version $version • Draft awaiting India-qualified legal review before public launch.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(section.heading, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        section.body,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
