class AppLabels {
  // Navigation
  static const Map<String, String> nav = {
    'home': 'Fie',
    'history': 'Nsɛm',
    'dashboard': 'Dashboard',
    'inventory': 'Agyapadeɛ',
    'settings': 'Nhyehyɛe',
  };

  // Index / Menu Items (Twi / English)
  static const Map<String, String> menu = {
    'dashboard': 'Dashboard',
    'dashboardDesc': 'Wo din din / Your money moves',
    'addStock': 'Nneɛma / Add Stock',
    'addStockDesc': 'Fa nneɛma bra / Restock inventory',
    'recordCost': 'Ka / Record Cost',
    'recordCostDesc': '记录 wo ka ho / Track expenses',
    'recordSales': 'Tɔn / Record Sales',
    'recordSalesDesc': '记录 wo tɔn / Log your sales',
    'receipt': 'Risit / Receipt',
    'receiptDesc': 'Wo risit / Your receipts',
    'referral': 'Frɛfrɛ / Referral',
    'referralDesc': 'Fa nkoa bra / Bring friends',
    'help': 'Mmoa / Help',
    'helpDesc': 'Sikasɛm / Business help',
    'settings': 'Nhyehyɛe / Settings',
    'settingsDesc': 'Sɛt wo ho / Customize',
  };

  // Voice / Record
  static const Map<String, String> voice = {
    'title': 'Kasa kyere me',
    'subtitle': 'Ask about your money',
    'hint': 'Mia me so na kasa. Yɛbɛte wo asɛm.',
    'play': 'Play',
    'pause': 'Pause',
    'restart': 'Reset',
    'mute': 'Mute',
    'done': 'ASA WO / DONE',
    'typeRequest': 'Kyerɛw / Type',
    'typeRequestDesc': 'Kyerɛw wo asɛm ma yɛn',
    'typeHint': 'sale 50 rice • cost 20 transport • stock rice 5 pcs cost 12',
    'detected': 'Detected:',
  };

  // Record Sales / Cost
  static const Map<String, String> record = {
    'saleTitle': 'Record Sales',
    'costTitle': 'Record Cost',
    'saleHint': 'e.g. Sold rice for 50 cedis',
    'costHint': 'e.g. Paid 20 cedis for transport',
    'amount': 'Amount (GH₵)',
    'amountHint': 'e.g. 50.00',
    'description': 'Description',
    'descriptionHint': 'e.g. Rice, Kenkey',
    'category': 'Category',
    'save': 'Save',
    'confirm': 'Confirm & Save',
    'saved': '✓ Saved / Ayi ama wo!',
  };

  // Categories (matches web)
  static const Map<String, String> categories = {
    'Food': 'Aduane',
    'Logistics': 'Akwantu',
    'Rent': 'Rent',
    'Utilities': 'Nneɛma',
    'Inventory': 'Agyapadeɛ',
    'Other': 'Nneɛma Foforo',
  };

  // Receipt
  static const Map<String, String> receipt = {
    'title': 'RISIT / RECEIPT',
    'auto': 'RISIT A ƐBA HO ARA / AUTO RECEIPT',
    'today': 'Ɛnnɛ / Today',
    'share': 'Kyɛ / Share',
    'download': 'Save / Download',
    'total': 'BOƆ NYINAA / TOTAL',
    'allReceipts': 'Nyinaa / All Receipts',
    'totalSales': 'Tɔn Nyinaa / Total Sales',
    'goBack': 'SAN KƆ AKYI / GO BACK',
    'noSales': 'Hwee nni hɔ seesei. Twerɛ wo nneɛma wotɔn ansa.',
    'noSalesEn': 'No sales today yet. Record a sale first.',
    'poweredBy': 'Powered by Business Padi 🟢',
    'downloaded': 'Ayi adi! / Downloaded!',
    'downloadedDesc': 'Risit picture ayi adi. Kyɛ wɔ WhatsApp.',
    'error': 'Asɛm bi aba / Error',
    'errorDesc': 'Ɛntumi anyɛ picture. / Could not create image.',
  };

  // Referral
  static const Map<String, String> referral = {
    'title': 'FRƐFRƐ / REFERRAL',
    'subtitle': 'KYƐ NA NYA / SHARE & EARN',
    'downloadTitle': 'Download Business Padi',
    'downloadDesc': 'Scan wo QR code no na wo download app no.',
    'yourCode': 'Wo Referral Code / Your Code',
    'shareTitle': 'Kyɛ ma wo nnamfoɔ / Share with friends',
    'shareDesc': 'Frɛ wo nnamfoɔ na wɔn nso bedi Business Padi ho dwuma.',
    'shareButton': 'Kyɛ / Share',
    'copyMessage': 'Yi nkra adi / Copy Message',
    'preview': 'Deɛ wɔbɛhwɛ / Preview',
    'copied': 'Ayi adi! / Copied!',
    'messageCopied': 'Nkra ayi adi! / Message copied!',
    'whatsappText': '🟢 Try *Business Padi* — the easiest way to track your sales & costs!\n\nSign up free with my link:\n👉 {link}\n\nReferral code: *{code}*\n\n📱 Works on any phone. Voice commands in Twi! 🇬🇭',
  };

  // Settings
  static const Map<String, String> settings = {
    'title': 'Nhyehyɛe / Settings',
    'subscription': 'Ahodɛ / Subscription',
    'pension': 'Ahodɛ Ahodoɔ / Pension',
    'phone': 'Phone',
    'phoneHint': 'Wo phone number',
    'momo': 'MoMo',
    'momoHint': 'Wo Mobile Money number',
    'email': 'Email',
    'language': 'Kasa / Language',
    'sound': 'Onyɛ / Sound',
    'save': 'Save / Savee',
    'logout': 'Gyae / Logout',
  };

  // Subscription
  static const Map<String, String> subscription = {
    'free': 'Free',
    'paid': 'Paid',
    'trialActive': 'Trial ({days} days left)',
    'trialExpired': 'Trial ended',
    'upgrade': 'Upgrade to Paid',
    'downgrade': 'Cancel Subscription',
    'monthly': 'Monthly',
    'yearly': 'Yearly (save {pct}%)',
    'price': 'GH₵ {price}/mo',
  };

  // Login
  static const Map<String, String> login = {
    'title': 'Log in / Sign up',
    'phoneHint': 'Phone number',
    'referralHint': 'Referral code (optional)',
    'login': 'Log in',
    'signup': 'Sign up',
    'hasAccount': 'Already have an account? Log in',
    'noAccount': "Don't have an account? Sign up",
    'loggingIn': 'Logging in...',
    'welcome': 'Akwaaba! Welcome to Business Padi 🟢',
    'trialStart': 'Your 3-month free trial starts now.',
  };

  // Dashboard
  static const Map<String, String> dashboard = {
    'title': 'Dashboard',
    'sales': 'Tɔn / Sales',
    'costs': 'Ka / Costs',
    'profit': 'Ɔsor / Profit',
    'pension': 'Ahodɛ Ahodoɔ / Pension',
    'categories': 'Nkyekyɛmu / Categories',
    'noData': 'Data biara nni hɔ.',
    'month': 'Bosome',
    'year': 'Mfiri',
    'all': 'Nyinaa',
  };

  // Notifications
  static const Map<String, String> notifications = {
    'title': 'Nkra / Notifications',
    'markAllRead': 'Read all',
    'empty': 'Nkra biara nni hɔ.\nNo notifications yet.',
    'info': 'INFO',
    'payment': 'SIKA',
    'warning': 'KƆKƆ',
    'reminder': 'NKAE',
  };

  // General CTA
  static const Map<String, String> cta = {
    'goBack': 'SAN KƆ AKYI / GO BACK',
    'done': 'ASA WO / DONE',
    'clear': 'Clear',
    'cancel': 'Cancel',
    'confirm': 'Confirm / Save',
  };
}
