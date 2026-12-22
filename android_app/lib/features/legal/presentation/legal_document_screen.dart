import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_metadata.dart';

class LegalDocumentSection {
  const LegalDocumentSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({
    required this.title,
    required this.version,
    required this.statusLabel,
    required this.draftDate,
    required this.lastUpdated,
    required this.effectiveDate,
    required this.disclaimer,
    required this.sections,
    super.key,
  });

  final String title;
  final String version;
  final String statusLabel;
  final String draftDate;
  final String lastUpdated;
  final String effectiveDate;
  final String disclaimer;
  final List<LegalDocumentSection> sections;

  factory LegalDocumentScreen.privacyPolicy() {
    return const LegalDocumentScreen(
      title: 'Privacy Policy (DPDP Act)',
      version: '1.0-draft',
      statusLabel: 'Draft',
      draftDate: '22 December 2026',
      lastUpdated: '22 December 2026',
      effectiveDate: 'Upon Public Launch',
      disclaimer:
          'Draft awaiting India-qualified legal review prior to public launch.',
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
          body: 'Data is processed based on your free, informed, specific consent for account sign-in, group coordination, exact integer-paise splits, privacy-safe notifications, support/grievance handling, and app security.',
        ),
        LegalDocumentSection(
          heading: '4. Group Item Visibility & Checkout Manifest',
          body: 'When you add items to a shared group order, approved product names, quantities, notes, and your display name are visible to active members and the group organizer inside the group and the Checkout Manifest so the organizer can place the external order accurately. Product details are not placed in public invite links, push notifications, or optional diagnostics.',
        ),
        LegalDocumentSection(
          heading: '5. External Retailer Checkout',
          body: 'When a group target is reached, HostelCart prepares a checkout manifest of approved products and quantities. If an official authorized integration is available, it may populate the retailer cart; otherwise the organizer opens the retailer app and adds items manually, verifying actual prices, availability, delivery address, and final bill before paying.',
        ),
        LegalDocumentSection(
          heading: '6. Service Providers & Sharing',
          body: 'We never sell personal data or shopping behavior. We use Google Firebase / Google Cloud (Auth, Firestore, Functions, Storage, FCM, App Check, Crashlytics, Analytics) strictly as processors to run HostelCart.',
        ),
        LegalDocumentSection(
          heading: '7. Retention & Account Deletion',
          body: 'Expired invite tokens and old notifications are purged on short schedules. You may request account deletion inside Profile → Settings → Account Deletion Request or via the public website (/delete-account). Profile data is deleted or anonymized subject to legal retention obligations.',
        ),
        LegalDocumentSection(
          heading: '8. Your Rights & Grievance Redressal',
          body:
              'Under the DPDP Act 2023 you have rights to access, correction, erasure, consent withdrawal, grievance redressal, and nomination. Contact: ${AppMetadata.contactEmail} · Website: ${AppMetadata.portfolioDisplay}. (Draft — requires India-qualified legal review prior to public launch.)',
        ),
      ],
    );
  }

  factory LegalDocumentScreen.terms() {
    return const LegalDocumentScreen(
      title: 'Terms & Conditions',
      version: '1.0',
      statusLabel: 'Final Draft',
      draftDate: '22 December 2026',
      lastUpdated: '22 December 2026',
      effectiveDate: 'Upon Public Launch',
      disclaimer: 'Final Draft prepared on 22 December 2026. Subject to final review by India-qualified legal counsel before public launch.',
      sections: [
        LegalDocumentSection(
          heading: '1. Acceptance of Terms & Eligibility',
          body: 'By creating an account, accessing, or using the HostelCart application ("HostelCart", "we", "our"), you agree to be bound by these Terms & Conditions ("Terms"). If you do not agree with any part of these Terms, please discontinue use of the app. You must be legally eligible under applicable Indian law to enter into a binding agreement or use the app with appropriate consent.',
        ),
        LegalDocumentSection(
          heading: '2. Nature of Service & Third-Party Retailers',
          body: 'HostelCart is a collaborative group-shopping coordination utility built for hostel residents, students, and local communities. HostelCart does not sell products, operate warehouses, place automatic orders, guarantee stock or delivery timelines, hold user funds, or act as an agent of Zepto, Blinkit, Swiggy Instamart, Flipkart Minutes, Amazon, or any other third-party retailer.',
        ),
        LegalDocumentSection(
          heading: '3. Account Security & Community Labels',
          body: 'You are responsible for maintaining the confidentiality of your account credentials and for all activity performed under your account. Hostel, PG, or community names displayed inside the app are user-entered labels unless explicitly verified. Never share OTPs, passwords, UPI PINs, card numbers, or bank credentials in item notes, group chats, or support tickets.',
        ),
        LegalDocumentSection(
          heading: '4. Group Orders & User-Entered Prices',
          body: 'Participants are solely responsible for the accuracy of the item names, quantities, notes, and unit prices they enter into a group order. HostelCart does not scrape, query unofficial APIs, or verify live pricing or product availability from third-party retailer platforms.',
        ),
        LegalDocumentSection(
          heading: '5. Planning Target vs. Final Retailer Checkout',
          body: 'Any Minimum Order Target shown in a group is a user-configured planning goal intended to help members coordinate orders (for example, to reach a free-delivery threshold). It is not a guarantee from any retailer. Actual minimum order values, delivery fees, handling charges, taxes, discounts, and item availability are determined solely by the third-party retailer app at checkout.',
        ),
        LegalDocumentSection(
          heading: '6. Cost Splitting & Integer-Paise Calculations',
          body: 'HostelCart performs currency calculations using whole-number integer paise to avoid floating-point rounding drift. Split results (Equal, Proportional, or Custom) are generated strictly from user-entered values and bill charges provided by the Checkout Coordinator. Participants should review the final breakdown before settling.',
        ),
        LegalDocumentSection(
          heading: '7. Peer-to-Peer Payments (No Wallet or Escrow)',
          body: 'HostelCart does not operate a digital wallet, escrow service, or built-in payment gateway. Status labels such as "Self-Reported" or "Acknowledged" exist strictly for coordination and record-keeping. All monetary settlements occur directly between participants outside HostelCart (for example, via UPI or cash). HostelCart is not liable for payment disputes between members.',
        ),
        LegalDocumentSection(
          heading: '8. Shared Checkout Manifest & External Ordering',
          body: 'Approved products, quantities, and notes added to a group are compiled into a Checkout Manifest visible to the group organizer and active participants so external checkout can be completed accurately. If an official authorized retailer integration is unavailable, the organizer adds items manually in the retailer app and confirms actual prices, availability, delivery address, and final payment directly.',
        ),
        LegalDocumentSection(
          heading: '9. Acceptable Use & Fair Conduct',
          body: 'You agree not to misuse HostelCart, attempt to bypass security rules, scrape or abuse invite links, impersonate others, harass participants, upload harmful content, or submit false payment claims or fraudulent support tickets.',
        ),
        LegalDocumentSection(
          heading: '10. Cancellations, Refunds & Trademarks',
          body: 'Cancellations, replacements, and refunds for delivered orders are governed exclusively by the respective third-party retailer\'s policies. All third-party retailer names, logos, and trademarks remain the property of their respective owners and are referenced solely for descriptive identification.',
        ),
        LegalDocumentSection(
          heading: '11. Suspension, Disclaimers & Limitation of Liability',
          body: 'Accounts that violate these Terms may be suspended or restricted with an audited reason. HostelCart is provided on an "as is" and "as available" basis without warranties of uninterrupted service, pricing accuracy, or third-party fulfillment. To the maximum extent permitted by applicable law, HostelCart and its developer shall not be liable for indirect, incidental, or consequential damages arising from group disputes or third-party retailer orders.',
        ),
        LegalDocumentSection(
          heading: '12. Governing Law, Updates & Contact',
          body:
              'These Terms shall be governed by and construed in accordance with the laws of India, subject to final legal review prior to public launch. We may update these Terms from time to time and revise the Last Updated date above; continued use of HostelCart after an update constitutes acceptance of the revised Terms.\n\nSupport & Legal Contact: ${AppMetadata.contactEmail}\nDeveloper Portfolio: ${AppMetadata.portfolioDisplay}',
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            color: colors.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Version $version • $statusLabel',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MetadataRow(label: 'Draft Date', value: draftDate),
                  const SizedBox(height: 4),
                  _MetadataRow(label: 'Last Updated', value: lastUpdated),
                  const SizedBox(height: 4),
                  _MetadataRow(label: 'Effective Date', value: effectiveDate),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Text(
                    disclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.heading,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
