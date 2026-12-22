class FaqItem {
  const FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });

  final String category;
  final String question;
  final String answer;
}

/// Comprehensive HostelCart FAQs shown inside the About Us screen.
const List<FaqItem> kHostelCartFaqs = [
  FaqItem(
    category: 'General',
    question: 'What is HostelCart?',
    answer: 'HostelCart is a privacy-first collaborative group-shopping app built for hostel residents, students, and local communities. It helps friends combine small orders to meet minimum order targets, split delivery and platform charges fairly, and keep personal items private.',
  ),
  FaqItem(
    category: 'General',
    question: 'Is HostelCart free to use?',
    answer: 'Yes. Creating groups, joining orders, splitting bills, and tracking contributions in HostelCart are completely free. We do not charge hidden commissions or wallet fees.',
  ),
  FaqItem(
    category: 'General',
    question: 'Does HostelCart place orders directly on Blinkit, Zepto, or Instamart?',
    answer: 'No. HostelCart is a coordination utility only. It does not place automatic orders on third-party retailer apps, guarantee stock or live prices, or represent Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, or Amazon. One designated coordinator places the final order manually in the retailer app.',
  ),
  FaqItem(
    category: 'Groups & Invites',
    question: 'How do I create a group order?',
    answer: 'Go to the Home or Groups tab and tap "Create a Group". Choose a group title, optional hostel/PG label, preferred retailer label, planning target amount, default charge split method, and deadline. You can then share the invite code or link with your friends.',
  ),
  FaqItem(
    category: 'Groups & Invites',
    question: 'How do I join a friend\'s group order?',
    answer: 'Tap "Join a Group" on the Home or Groups tab and enter the invite code shared by your friend. Always verify the group title and host before adding your items or contribution.',
  ),
  FaqItem(
    category: 'Groups & Invites',
    question: 'Do invite links reveal what items are inside the group?',
    answer: 'Never. Public invite links and share cards only show safe group details like the group title and invite code. Private cart item names, quantities, notes, and URLs are never included in invite previews.',
  ),
  FaqItem(
    category: 'Checkout',
    question: 'How does checkout on Zepto, Blinkit, or Instamart work?',
    answer: 'When the group target is complete (for example ₹199 / ₹199), the organizer taps "Checkout on Zepto" (or the selected retailer). HostelCart prepares a complete checkout manifest with all approved products and quantities. If an official authorized integration is available, it populates the cart; otherwise the organizer opens the retailer app and adds the items manually using the checklist alongside HostelCart, then verifies prices, delivery address, and final bill before paying.',
  ),
  FaqItem(
    category: 'Checkout',
    question: 'Can the group organizer see the products and quantities added?',
    answer: 'Yes. All approved group items, quantities, and contributor names are visible inside the group and the Checkout Manifest so the organizer knows exactly what to add on the quick-commerce platform during checkout.',
  ),
  FaqItem(
    category: 'Checkout',
    question: 'Can I copy the full checkout product list?',
    answer: 'Yes. On the Checkout screen, tap "Copy List" (or "Checkout on {Retailer}") to copy a clean summary of all product names, quantities, and contributor names so you can refer to it quickly while placing the order.',
  ),
  FaqItem(
    category: 'Privacy',
    question: 'Are my item names included in push notifications or analytics?',
    answer: 'No. Public notifications, invite links, logs, and optional diagnostics remain privacy-safe. Product details stay inside the group order and checkout manifest for active group members.',
  ),
  FaqItem(
    category: 'Cost Splitting',
    question: 'How are delivery fees, handling charges, and discounts split?',
    answer: 'After entering the final retailer bill charges and discounts, HostelCart calculates each member\'s exact share automatically using the group\'s split method (Equal, Proportional, or Custom).',
  ),
  FaqItem(
    category: 'Cost Splitting',
    question: 'What is the difference between Equal, Proportional, and Custom splits?',
    answer: 'Equal split divides extra charges and discounts evenly among all active members. Proportional split assigns charges based on each member\'s share of the subtotal (fair when one person orders ₹500 and another orders ₹50). Custom split lets the host assign exact rupee shares manually.',
  ),
  FaqItem(
    category: 'Cost Splitting',
    question:
        'Why are HostelCart calculations accurate down to the exact paisa?',
    answer: 'All currency values in HostelCart are stored and calculated as whole-number integer paise rather than floating-point decimals. This prevents rounding drift so the sum of individual shares always matches the exact final bill total.',
  ),
  FaqItem(
    category: 'Cost Splitting',
    question: 'What does the Minimum Order Target mean?',
    answer: 'The Minimum Order Target is a planning goal set by the group creator (for example, ₹199 or ₹499 to unlock free delivery). It is not a guarantee from the retailer app; actual minimum order values, taxes, and fees are determined at retailer checkout.',
  ),
  FaqItem(
    category: 'Payments',
    question: 'Does HostelCart have a built-in wallet or payment gateway?',
    answer: 'No. HostelCart does not hold money, operate an escrow wallet, or collect UPI PINs, OTPs, card numbers, or bank credentials. Members settle their share directly peer-to-peer (for example via UPI or cash) outside the app and mark payments as Self-Reported or Acknowledged.',
  ),
  FaqItem(
    category: 'Orders & Changes',
    question: 'Can I edit or remove my items after adding them?',
    answer: 'Yes, as long as the group order is still open. Open the group, tap your item to edit quantity, price, or notes, or remove it. Your aggregate contribution updates automatically.',
  ),
  FaqItem(
    category: 'Orders & Changes',
    question: 'What happens once a group order is locked?',
    answer: 'When a group order is locked for checkout, members can no longer freely add or modify items so the coordinator gets a stable final total. If you missed something, contact the group coordinator before the final retailer order is placed.',
  ),
  FaqItem(
    category: 'App & Settings',
    question: 'Can I switch between Light and Dark mode?',
    answer: 'Yes. Open Profile → Settings → Theme Mode and choose System, Light, or Dark. You can also configure your default Private Cart Mode, default split method, and notification preferences there.',
  ),
  FaqItem(
    category: 'Support & Account',
    question: 'How do I report a bug, privacy concern, or raise a complaint?',
    answer: 'Open Profile → Help & Support and tap "Raise Complaint". Fill in your details, choose the issue category, and describe the problem. Privacy and misconduct reports are automatically escalated as high priority. Never include passwords, OTPs, or UPI PINs in tickets.',
  ),
  FaqItem(
    category: 'Support & Account',
    question: 'How can I export my data or delete my account?',
    answer: 'Under the DPDP Act 2023, you can request a copy of your account data or account deletion via Profile → Settings → Export My Data / Account Deletion Request, or by submitting a ticket under Help & Support. Please close or exit active groups before deleting your account.',
  ),
];
