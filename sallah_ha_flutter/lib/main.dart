import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SallahHaWebApp());
}

class SallahHaWebApp extends StatefulWidget {
  const SallahHaWebApp({super.key});

  @override
  State<SallahHaWebApp> createState() => _SallahHaWebAppState();
}

class _SallahHaWebAppState extends State<SallahHaWebApp> {
  bool isArabic = true;

  void toggleLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: isArabic ? 'صلّحها - منصة الصيانة المنزلية' : 'Sallah-Ha Platform',
      debugShowCheckedModeBanner: false,
      locale: isArabic ? const Locale('ar', 'SD') : const Locale('en', 'US'),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF008080), // Teal
          primary: const Color(0xFF008080),
          secondary: const Color(0xFFE0A96D), // Warm Amber
        ),
        useMaterial3: true,
        fontFamily: 'Tajawal',
      ),
      home: MainWebShell(
        isArabic: isArabic,
        onToggleLanguage: toggleLanguage,
      ),
    );
  }
}

class MainWebShell extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;

  const MainWebShell({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
  });

  @override
  State<MainWebShell> createState() => _MainWebShellState();
}

class _MainWebShellState extends State<MainWebShell> {
  int currentTab = 0;

  // Global Mock Booking State for Interactivity
  String? selectedService;
  String selectedDistrict = 'الرياض (Riyadh)';
  String textDescription = '';
  bool isRecordingVoice = false;
  bool voiceNoteRecorded = false;
  String paymentMethod = 'BANKAK'; // BANKAK, OCASH, FAWRY, COD
  bool isOrderSubmitted = false;
  String bookingId = 'SH-2026-8841';

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final textDirection = isAr ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Brand Logo
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF008080),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.build_circle, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isAr ? 'صلّحها (Sallah-Ha)' : 'Sallah-Ha Platform',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF008080),
                        ),
                      ),
                      const SizedBox(width: 24),

                      // Navigation Tabs
                      _NavButton(
                        label: isAr ? 'الرئيسية والخدمات' : 'Home & Services',
                        icon: Icons.home_repair_service,
                        isActive: currentTab == 0,
                        onTap: () => setState(() => currentTab = 0),
                      ),
                      const SizedBox(width: 8),
                      _NavButton(
                        label: isAr ? 'طلب خدمة (متعدد الوسائط)' : 'Book Service',
                        icon: Icons.add_circle_outline,
                        isActive: currentTab == 1,
                        onTap: () => setState(() => currentTab = 1),
                      ),
                      const SizedBox(width: 8),
                      _NavButton(
                        label: isAr ? 'الدفع والأمان (Escrow)' : 'Checkout & Escrow',
                        icon: Icons.account_balance_wallet,
                        isActive: currentTab == 2,
                        onTap: () => setState(() => currentTab = 2),
                      ),
                      const SizedBox(width: 8),
                      _NavButton(
                        label: isAr ? 'لوحة التحكم والعمليات' : 'Ops Dashboard',
                        icon: Icons.dashboard_customize,
                        isActive: currentTab == 3,
                        onTap: () => setState(() => currentTab = 3),
                      ),
                      const SizedBox(width: 16),

                      // Language Toggle Button
                      OutlinedButton.icon(
                        onPressed: widget.onToggleLanguage,
                        icon: const Icon(Icons.language, size: 18),
                        label: Text(isAr ? 'English' : 'عربي (سوداني)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF008080),
                          side: const BorderSide(color: Color(0xFF008080)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        body: IndexedStack(
          index: currentTab,
          children: [
            // Tab 0: Home & Services Portal
            _HomePortalTab(
              isAr: isAr,
              onSelectService: (serviceName) {
                setState(() {
                  selectedService = serviceName;
                  currentTab = 1; // Move to booking simulator
                });
              },
            ),

            // Tab 1: Multi-Modal Booking Simulator
            _MultiModalBookingTab(
              isAr: isAr,
              selectedService: selectedService,
              selectedDistrict: selectedDistrict,
              textDescription: textDescription,
              isRecordingVoice: isRecordingVoice,
              voiceNoteRecorded: voiceNoteRecorded,
              onDistrictChanged: (val) => setState(() => selectedDistrict = val),
              onTextChanged: (val) => setState(() => textDescription = val),
              onToggleVoiceRecord: () {
                setState(() {
                  if (isRecordingVoice) {
                    isRecordingVoice = false;
                    voiceNoteRecorded = true;
                  } else {
                    isRecordingVoice = true;
                  }
                });
              },
              onProceedToPayment: () => setState(() => currentTab = 2),
            ),

            // Tab 2: Escrow & Local Payment Simulator (Bankak / Ocash / COD)
            _PaymentCheckoutTab(
              isAr: isAr,
              selectedService: selectedService ?? (isAr ? 'صيانة سباكة طارئة' : 'Emergency Plumbing'),
              district: selectedDistrict,
              paymentMethod: paymentMethod,
              isOrderSubmitted: isOrderSubmitted,
              bookingId: bookingId,
              onMethodChanged: (val) => setState(() => paymentMethod = val),
              onSubmitOrder: () {
                setState(() {
                  isOrderSubmitted = true;
                });
              },
            ),

            // Tab 3: Platform Operations & Dispatcher Web Dashboard
            _OperationsDashboardTab(
              isAr: isAr,
              bookingId: bookingId,
              isOrderSubmitted: isOrderSubmitted,
              selectedService: selectedService ?? (isAr ? 'صيانة سباكة طارئة' : 'Emergency Plumbing'),
              district: selectedDistrict,
              paymentMethod: paymentMethod,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(
        icon,
        color: isActive ? const Color(0xFF008080) : Colors.grey[700],
        size: 20,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: isActive ? const Color(0xFF008080) : Colors.grey[800],
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      style: TextButton.styleFrom(
        backgroundColor: isActive ? const Color(0xFF008080).withValues(alpha: 0.1) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 0: HOME PORTAL & SERVICES VIEW
// -----------------------------------------------------------------------------
class _HomePortalTab extends StatelessWidget {
  final bool isAr;
  final Function(String) onSelectService;

  const _HomePortalTab({required this.isAr, required this.onSelectService});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF008080), Color(0xFF004D4D)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Column(
              children: [
                // Warranty Badge Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0A96D),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          isAr
                              ? 'ضمان جودة لمدة 7 أيام + نظام الدفع الآمن (Escrow)'
                              : '7-Day Service Warranty & Escrow Protected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isAr
                      ? 'منصة صلّحها للخدمات المنزلية والمهن الماهرة في السودان'
                      : 'Sallah-Ha Home Maintenance & Trades Ecosystem in Sudan',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isAr
                      ? 'ربط مباشر مع فنيين موثقين (فيش جنائي + هوية وطنية + ضامن) في الخرطوم، بورتسودان، والولايات.'
                      : 'Connecting homeowners & B2B with verified professionals in Khartoum, Port Sudan & states.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),

          // Categories Grid
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'اختر نوع الخدمة المطلوبة:' : 'Select Service Category:',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 600 ? 2 : 1);
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                      children: [
                        _CategoryCard(
                          title: isAr ? 'سباكة (Plumbing)' : 'Plumbing',
                          desc: isAr ? 'إصلاح التسريبات، تركيب المضخات والخلاطات' : 'Leaks, pumps, and pipe repair',
                          icon: Icons.water_drop,
                          color: Colors.blue,
                          onTap: () => onSelectService(isAr ? 'صيانة سباكة' : 'Plumbing Service'),
                        ),
                        _CategoryCard(
                          title: isAr ? 'كهرباء (Electrical)' : 'Electrical',
                          desc: isAr ? 'صيانة المولدات، اللوحات، وتمديدات المباني' : 'Generators, panels, and wiring',
                          icon: Icons.bolt,
                          color: Colors.amber[800]!,
                          onTap: () => onSelectService(isAr ? 'صيانة كهرباء' : 'Electrical Service'),
                        ),
                        _CategoryCard(
                          title: isAr ? 'تكييف وتبريد (AC/HVAC)' : 'AC & Cooling',
                          desc: isAr ? 'شحن فريون، صيانة مكيفات اسبليت وشباك' : 'Freon recharge & AC servicing',
                          icon: Icons.ac_unit,
                          color: Colors.cyan[700]!,
                          onTap: () => onSelectService(isAr ? 'صيانة مكيفات' : 'AC Servicing'),
                        ),
                        _CategoryCard(
                          title: isAr ? 'أجهزة منزلية (Appliance)' : 'Appliance Repair',
                          desc: isAr ? 'غسالات، ثلاجات، وأفران كهربائية' : 'Washers, fridges & electric stoves',
                          icon: Icons.kitchen,
                          color: Colors.deepOrange,
                          onTap: () => onSelectService(isAr ? 'صيانة أجهزة منزلية' : 'Appliance Repair'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                radius: 28,
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 1: MULTI-MODAL BOOKING SIMULATOR
// -----------------------------------------------------------------------------
class _MultiModalBookingTab extends StatelessWidget {
  final bool isAr;
  final String? selectedService;
  final String selectedDistrict;
  final String textDescription;
  final bool isRecordingVoice;
  final bool voiceNoteRecorded;
  final ValueChanged<String> onDistrictChanged;
  final ValueChanged<String> onTextChanged;
  final VoidCallback onToggleVoiceRecord;
  final VoidCallback onProceedToPayment;

  const _MultiModalBookingTab({
    required this.isAr,
    required this.selectedService,
    required this.selectedDistrict,
    required this.textDescription,
    required this.isRecordingVoice,
    required this.voiceNoteRecorded,
    required this.onDistrictChanged,
    required this.onTextChanged,
    required this.onToggleVoiceRecord,
    required this.onProceedToPayment,
  });

  @override
  Widget build(BuildContext context) {
    final districts = [
      'الرياض (Riyadh)',
      'العمودية / بورتسودان (Al-Amoodiya Port Sudan)',
      'العمارة (Amarat)',
      'بحري - الشعبية (Bahri)',
      'أومدرمان - الثورة (Omdurman)',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.touch_app, color: Color(0xFF008080), size: 28),
                  const SizedBox(width: 10),
                  Text(
                    isAr ? 'تقديم طلب جديد (متعدد الوسائط)' : 'Create Service Request (Multi-Modal)',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(height: 30),

              // Selected Service Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF008080).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF008080)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${isAr ? "الخدمة المختارة:" : "Selected Service:"} ${selectedService ?? (isAr ? "صيانة سباكة طارئة" : "Emergency Plumbing")}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Geolocation & District Picker
              Text(
                isAr ? '1. التحديد الجغرافي والحي / المنطقة:' : '1. District & Geolocation:',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: selectedDistrict,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on, color: Color(0xFF008080)),
                ),
                items: districts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) onDistrictChanged(val);
                },
              ),
              const SizedBox(height: 20),

              // Multi-Modal Inputs: Text + Voice Note + Image
              Text(
                isAr ? '2. وصف المشكلة (نصي / ملاحظة صوتية / صور):' : '2. Issue Description (Text, Voice Note, Photos):',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: isAr
                      ? 'اكتب تفاصيل العطل هنا (مثال: تسريب مياه تحت الحوض في المطبخ)...'
                      : 'Describe the issue here (e.g. water leak under kitchen sink)...',
                  border: const OutlineInputBorder(),
                ),
                onChanged: onTextChanged,
              ),
              const SizedBox(height: 16),

              // Voice Note Simulator Button
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: onToggleVoiceRecord,
                    icon: Icon(
                      isRecordingVoice ? Icons.stop : Icons.mic,
                      color: Colors.white,
                    ),
                    label: Text(
                      isRecordingVoice
                          ? (isAr ? 'جاري التسجيل... (اضغط للإيقاف)' : 'Recording... (Tap to stop)')
                          : (isAr ? 'تسجيل ملاحظة صوتية باللهجة السودانية' : 'Record Voice Note'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRecordingVoice ? Colors.red : const Color(0xFF008080),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  if (voiceNoteRecorded)
                    Chip(
                      avatar: const Icon(Icons.play_arrow, color: Color(0xFF008080)),
                      label: Text(isAr ? 'تم تسجيل ملاحظة صوتية (0:14 د)' : 'Voice Note Recorded (0:14s)'),
                      backgroundColor: const Color(0xFF008080).withValues(alpha: 0.1),
                    ),
                ],
              ),
              const SizedBox(height: 28),

              // Proceed Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: onProceedToPayment,
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  label: Text(
                    isAr ? 'المتابعة إلى اختيار طريقة الدفع والضمان' : 'Proceed to Payment & Escrow',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF008080),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 2: ESCROW & PAYMENT CHECKOUT SIMULATOR
// -----------------------------------------------------------------------------
class _PaymentCheckoutTab extends StatefulWidget {
  final bool isAr;
  final String selectedService;
  final String district;
  final String paymentMethod;
  final bool isOrderSubmitted;
  final String bookingId;
  final ValueChanged<String> onMethodChanged;
  final VoidCallback onSubmitOrder;

  const _PaymentCheckoutTab({
    required this.isAr,
    required this.selectedService,
    required this.district,
    required this.paymentMethod,
    required this.isOrderSubmitted,
    required this.bookingId,
    required this.onMethodChanged,
    required this.onSubmitOrder,
  });

  @override
  State<_PaymentCheckoutTab> createState() => _PaymentCheckoutTabState();
}

class _PaymentCheckoutTabState extends State<_PaymentCheckoutTab> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: widget.isOrderSubmitted
              ? _OrderSuccessView(isAr: widget.isAr, bookingId: widget.bookingId)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield, color: Color(0xFF008080), size: 28),
                        const SizedBox(width: 10),
                        Text(
                          widget.isAr ? 'الدفع الآمن ونظام الضمان (Escrow System)' : 'Secure Escrow & Local Payment',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 30),

                    // Order Summary Box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        children: [
                          _SummaryRow(
                            label: widget.isAr ? 'الخدمة:' : 'Service:',
                            value: widget.selectedService,
                          ),
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label: widget.isAr ? 'المنطقة:' : 'Location:',
                            value: widget.district,
                          ),
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label: widget.isAr ? 'القيمة التقديرية (شاملة الضمان):' : 'Estimated Price (Warranty Included):',
                            value: '8,500 جنيه سوداني (SDG)',
                            isHighlight: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Escrow Notice Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0A96D).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0A96D)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock, color: Color(0xFFE0A96D)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.isAr
                                  ? 'آلية الضمان (Escrow): يتم احتفاظ بالمال في محفظة أمان المنصة ولا يُحرر للفني إلا بعد تأكيد استلام الخدمة ورضاك التام.'
                                  : 'Escrow Protection: Funds are held safely in-app and only released to the technician upon your confirmation of completed work.',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Payment Methods Selection
                    Text(
                      widget.isAr ? 'اختر طريقة الدفع المحلية (السودان):' : 'Select Local Sudanese Payment Gateway:',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 12),

                    _PaymentMethodOption(
                      title: widget.isAr ? 'بنكك (Bankak - بنك الخرطوم)' : 'Bankak (Bank of Khartoum Direct Transfer)',
                      subtitle: widget.isAr ? 'تحويل مباشر إلى حساب الضمان بالمنصة' : 'Direct transfer to platform escrow',
                      value: 'BANKAK',
                      groupValue: widget.paymentMethod,
                      onSelect: widget.onMethodChanged,
                    ),
                    _PaymentMethodOption(
                      title: widget.isAr ? 'أوكتين / أوكاش (Ocash)' : 'Ocash Wallet Transfer',
                      value: 'OCASH',
                      groupValue: widget.paymentMethod,
                      onSelect: widget.onMethodChanged,
                    ),
                    _PaymentMethodOption(
                      title: widget.isAr ? 'فوري (Fawry Payment Gateway)' : 'Fawry Payment Gateway',
                      value: 'FAWRY',
                      groupValue: widget.paymentMethod,
                      onSelect: widget.onMethodChanged,
                    ),
                    _PaymentMethodOption(
                      title: widget.isAr ? 'الدفع نقداً عند الإنجاز (COD + خصم عمولة محفظة الفني)' : 'Cash on Delivery (COD + Tech Wallet Lock)',
                      subtitle: widget.isAr ? 'يتم اقتطاع نسبة 15% من محفظة الفني كضمان' : 'Platform locks 15% commission from technician wallet',
                      value: 'COD',
                      groupValue: widget.paymentMethod,
                      onSelect: widget.onMethodChanged,
                    ),
                    const SizedBox(height: 24),

                    // Confirm Order Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: widget.onSubmitOrder,
                        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                        label: Text(
                          widget.isAr ? 'تأكيد الطلب وحجز المبلغ في الأمان (Escrow)' : 'Confirm Booking & Lock Escrow',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF008080),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String> onSelect;

  const _PaymentMethodOption({
    required this.title,
    this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () => onSelect(value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? const Color(0xFF008080) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  if (subtitle != null)
                    Text(subtitle!, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isHighlight ? const Color(0xFF008080) : Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _OrderSuccessView extends StatelessWidget {
  final bool isAr;
  final String bookingId;

  const _OrderSuccessView({required this.isAr, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.task_alt, color: Color(0xFF008080), size: 70),
        const SizedBox(height: 16),
        Text(
          isAr ? 'تم إرسال الطلب وحفظ المبلغ في الضمان بنجاح!' : 'Order Placed & Escrow Locked Successfully!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF008080)),
        ),
        const SizedBox(height: 8),
        Text(
          '${isAr ? "رقم الطلب:" : "Booking Reference:"} $bookingId',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.teal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                isAr
                    ? 'جاري توجيه الطلب لأقرب فني سباكة موثق ضمن نطاق 10 كم في حيك...'
                    : 'Dispatching order to nearest verified plumber within 10km radius...',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              const LinearProgressIndicator(color: Color(0xFF008080)),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 3: PLATFORM OPERATIONS & DISPATCHER WEB DASHBOARD
// -----------------------------------------------------------------------------
class _OperationsDashboardTab extends StatelessWidget {
  final bool isAr;
  final String bookingId;
  final bool isOrderSubmitted;
  final String selectedService;
  final String district;
  final String paymentMethod;

  const _OperationsDashboardTab({
    required this.isAr,
    required this.bookingId,
    required this.isOrderSubmitted,
    required this.selectedService,
    required this.district,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.admin_panel_settings, color: Color(0xFF008080), size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isAr ? 'لوحة تحكم العمليات وإدارة الطلبات (Admin Operations Portal)' : 'Operations & Dispatcher Web Dashboard',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Dashboard Metrics Cards
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                    child: _MetricCard(
                      title: isAr ? 'إجمالي الطلبات اليوم' : 'Active Orders Today',
                      value: '42',
                      icon: Icons.assignment,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(
                    width: constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                    child: _MetricCard(
                      title: isAr ? 'الفنيون المتوفرون (PostGIS)' : 'Online Techs (PostGIS)',
                      value: '18',
                      icon: Icons.person_pin_circle,
                      color: Colors.green,
                    ),
                  ),
                  SizedBox(
                    width: constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                    child: _MetricCard(
                      title: isAr ? 'المبالغ المعلقة بالضمان (Escrow)' : 'Escrow Locked (SDG)',
                      value: '357,000 SDG',
                      icon: Icons.lock_clock,
                      color: const Color(0xFFE0A96D),
                    ),
                  ),
                  SizedBox(
                    width: constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                    child: _MetricCard(
                      title: isAr ? 'مطالبات الضمان Active' : '7-Day Warranty Claims',
                      value: '2',
                      icon: Icons.verified_user,
                      color: Colors.purple,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),

          // Live Orders Table
          Text(
            isAr ? 'جدول الطلبات المباشرة والتوجيه الميداني:' : 'Live Order Dispatch Pipeline:',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: DataTable(
                columns: [
                  DataColumn(label: Text(isAr ? 'رقم الطلب' : 'Booking ID')),
                  DataColumn(label: Text(isAr ? 'الخدمة' : 'Service')),
                  DataColumn(label: Text(isAr ? 'المنطقة' : 'District')),
                  DataColumn(label: Text(isAr ? 'طريقة الدفع' : 'Payment')),
                  DataColumn(label: Text(isAr ? 'حالة الطلب' : 'Pipeline Status')),
                  DataColumn(label: Text(isAr ? 'الفني الموجه' : 'Assigned Tech')),
                ],
                rows: [
                  if (isOrderSubmitted)
                    DataRow(
                      cells: [
                        DataCell(Text(bookingId, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(selectedService)),
                        DataCell(Text(district)),
                        DataCell(Text(paymentMethod)),
                        DataCell(
                          Chip(
                            label: Text(isAr ? 'جاري التوجيه' : 'TECHNICIAN_ASSIGNED'),
                            backgroundColor: Colors.amber.withValues(alpha: 0.2),
                          ),
                        ),
                        DataCell(Text(isAr ? 'عثمان إبراهيم (سباك)' : 'Osman Ibrahim (Plumber)')),
                      ],
                    ),
                  DataRow(
                    cells: [
                      const DataCell(Text('SH-2026-8840')),
                      DataCell(Text(isAr ? 'صيانة مكيف اسبليت' : 'AC Split Maintenance')),
                      DataCell(Text(isAr ? 'بورتسودان - حي المطار' : 'Port Sudan - Matar')),
                      const DataCell(Text('BANKAK')),
                      DataCell(
                        Chip(
                          label: Text(isAr ? 'في الطريق' : 'EN_ROUTE'),
                          backgroundColor: Colors.blue.withValues(alpha: 0.2),
                        ),
                      ),
                      DataCell(Text(isAr ? 'محمد أحمد (تكييف)' : 'Mohamed Ahmed (HVAC)')),
                    ],
                  ),
                  DataRow(
                    cells: [
                      const DataCell(Text('SH-2026-8839')),
                      DataCell(Text(isAr ? 'إصلاح لوحة كهرباء' : 'Electrical Panel Repair')),
                      DataCell(Text(isAr ? 'الخرطوم - العمارة' : 'Khartoum - Amarat')),
                      const DataCell(Text('COD')),
                      DataCell(
                        Chip(
                          label: Text(isAr ? 'مكتمل (ضمان 7 أيام)' : 'COMPLETED (WARRANTY)'),
                          backgroundColor: Colors.green.withValues(alpha: 0.2),
                        ),
                      ),
                      DataCell(Text(isAr ? 'طارق علي (كهربائي)' : 'Tariq Ali (Electrician)')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            radius: 20,
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
