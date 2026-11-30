import 'package:flutter/material.dart';

class CountryDialCode {
  final String name;
  final String dialCode;
  final String flag;
  final String isoCode;
  final String region;
  final int minDigits;
  final int maxDigits;
  final String example;
  final bool isPopular;

  const CountryDialCode({
    required this.name,
    required this.dialCode,
    required this.flag,
    this.isoCode = '',
    this.region = 'International',
    this.minDigits = 8,
    this.maxDigits = 10,
    this.example = '',
    this.isPopular = false,
  });
}

const List<CountryDialCode> supportedCountries = [
  CountryDialCode(
    name: 'Burkina Faso',
    dialCode: '+226',
    flag: '🇧🇫',
    isoCode: 'BF',
    region: 'Afrique de l\'Ouest',
    minDigits: 8,
    maxDigits: 8,
    example: '70 12 34 56',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Côte d\'Ivoire',
    dialCode: '+225',
    flag: '🇨🇮',
    isoCode: 'CI',
    region: 'Afrique de l\'Ouest',
    minDigits: 10,
    maxDigits: 10,
    example: '07 08 09 10 11',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Sénégal',
    dialCode: '+221',
    flag: '🇸🇳',
    isoCode: 'SN',
    region: 'Afrique de l\'Ouest',
    minDigits: 9,
    maxDigits: 9,
    example: '77 123 45 67',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Mali',
    dialCode: '+223',
    flag: '🇲🇱',
    isoCode: 'ML',
    region: 'Afrique de l\'Ouest',
    minDigits: 8,
    maxDigits: 8,
    example: '65 43 21 00',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Bénin',
    dialCode: '+229',
    flag: '🇧🇯',
    isoCode: 'BJ',
    region: 'Afrique de l\'Ouest',
    minDigits: 8,
    maxDigits: 8,
    example: '97 00 11 22',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Togo',
    dialCode: '+228',
    flag: '🇹🇬',
    isoCode: 'TG',
    region: 'Afrique de l\'Ouest',
    minDigits: 8,
    maxDigits: 8,
    example: '90 12 34 56',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Niger',
    dialCode: '+227',
    flag: '🇳🇪',
    isoCode: 'NE',
    region: 'Afrique de l\'Ouest',
    minDigits: 8,
    maxDigits: 8,
    example: '96 12 34 56',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Guinée',
    dialCode: '+224',
    flag: '🇬🇳',
    isoCode: 'GN',
    region: 'Afrique de l\'Ouest',
    minDigits: 9,
    maxDigits: 9,
    example: '620 12 34 56',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Cameroun',
    dialCode: '+237',
    flag: '🇨🇲',
    isoCode: 'CM',
    region: 'Afrique Centrale',
    minDigits: 9,
    maxDigits: 9,
    example: '6 70 12 34 56',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Gabon',
    dialCode: '+241',
    flag: '🇬🇦',
    isoCode: 'GA',
    region: 'Afrique Centrale',
    minDigits: 8,
    maxDigits: 8,
    example: '74 12 34 56',
  ),
  CountryDialCode(
    name: 'Congo (Brazzaville)',
    dialCode: '+242',
    flag: '🇨🇬',
    isoCode: 'CG',
    region: 'Afrique Centrale',
    minDigits: 9,
    maxDigits: 9,
    example: '06 123 4567',
  ),
  CountryDialCode(
    name: 'RDC (Kinshasa)',
    dialCode: '+243',
    flag: '🇨🇩',
    isoCode: 'CD',
    region: 'Afrique Centrale',
    minDigits: 9,
    maxDigits: 9,
    example: '81 234 5678',
  ),
  CountryDialCode(
    name: 'Tchad',
    dialCode: '+235',
    flag: '🇹🇩',
    isoCode: 'TD',
    region: 'Afrique Centrale',
    minDigits: 8,
    maxDigits: 8,
    example: '66 12 34 56',
  ),
  CountryDialCode(
    name: 'Mauritanie',
    dialCode: '+222',
    flag: '🇲🇷',
    isoCode: 'MR',
    region: 'Afrique de l\'Ouest',
    minDigits: 8,
    maxDigits: 8,
    example: '45 12 34 56',
  ),
  CountryDialCode(
    name: 'Ghana',
    dialCode: '+233',
    flag: '🇬🇭',
    isoCode: 'GH',
    region: 'Afrique de l\'Ouest',
    minDigits: 9,
    maxDigits: 9,
    example: '24 123 4567',
  ),
  CountryDialCode(
    name: 'Nigéria',
    dialCode: '+234',
    flag: '🇳🇬',
    isoCode: 'NG',
    region: 'Afrique de l\'Ouest',
    minDigits: 10,
    maxDigits: 10,
    example: '802 123 4567',
  ),
  CountryDialCode(
    name: 'Maroc',
    dialCode: '+212',
    flag: '🇲🇦',
    isoCode: 'MA',
    region: 'Maghreb',
    minDigits: 9,
    maxDigits: 9,
    example: '6 12 34 56 78',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Algérie',
    dialCode: '+213',
    flag: '🇩🇿',
    isoCode: 'DZ',
    region: 'Maghreb',
    minDigits: 9,
    maxDigits: 9,
    example: '5 50 12 34 56',
  ),
  CountryDialCode(
    name: 'Tunisie',
    dialCode: '+216',
    flag: '🇹🇳',
    isoCode: 'TN',
    region: 'Maghreb',
    minDigits: 8,
    maxDigits: 8,
    example: '20 123 456',
  ),
  CountryDialCode(
    name: 'France',
    dialCode: '+33',
    flag: '🇫🇷',
    isoCode: 'FR',
    region: 'International',
    minDigits: 9,
    maxDigits: 9,
    example: '6 12 34 56 78',
    isPopular: true,
  ),
  CountryDialCode(
    name: 'Belgique',
    dialCode: '+32',
    flag: '🇧🇪',
    isoCode: 'BE',
    region: 'International',
    minDigits: 9,
    maxDigits: 9,
    example: '470 12 34 56',
  ),
  CountryDialCode(
    name: 'Suisse',
    dialCode: '+41',
    flag: '🇨🇭',
    isoCode: 'CH',
    region: 'International',
    minDigits: 9,
    maxDigits: 9,
    example: '78 123 45 67',
  ),
  CountryDialCode(
    name: 'Canada',
    dialCode: '+1',
    flag: '🇨🇦',
    isoCode: 'CA',
    region: 'International',
    minDigits: 10,
    maxDigits: 10,
    example: '416 123 4567',
  ),
  CountryDialCode(
    name: 'États-Unis',
    dialCode: '+1',
    flag: '🇺🇸',
    isoCode: 'US',
    region: 'International',
    minDigits: 10,
    maxDigits: 10,
    example: '202 555 0123',
  ),
  CountryDialCode(
    name: 'Royaume-Uni',
    dialCode: '+44',
    flag: '🇬🇧',
    isoCode: 'GB',
    region: 'International',
    minDigits: 10,
    maxDigits: 10,
    example: '7911 123456',
  ),
  CountryDialCode(
    name: 'Allemagne',
    dialCode: '+49',
    flag: '🇩🇪',
    isoCode: 'DE',
    region: 'International',
    minDigits: 10,
    maxDigits: 11,
    example: '151 12345678',
  ),
];

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final CountryDialCode selectedCountry;
  final ValueChanged<CountryDialCode> onCountryChanged;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final String? hintText;
  final String? labelText;
  final FormFieldValidator<String>? customValidator;
  final bool isRequired;

  const PhoneInputField({
    super.key,
    required this.controller,
    required this.selectedCountry,
    required this.onCountryChanged,
    this.focusNode,
    this.onFieldSubmitted,
    this.hintText,
    this.labelText,
    this.customValidator,
    this.isRequired = true,
  });

  void _showCountryPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        String selectedRegion = 'Tous';
        final searchController = TextEditingController();

        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 540,
              maxHeight: MediaQuery.of(ctx).size.height * 0.75,
            ),
            child: Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              decoration: BoxDecoration(
                color: Theme.of(ctx).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x280F172A),
                    blurRadius: 30,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: StatefulBuilder(
                builder: (modalContext, setModalState) {
                  // Filter countries by search query and region
                  final filtered = supportedCountries.where((c) {
                    final q = searchQuery.toLowerCase().trim();
                    final matchesQuery = q.isEmpty ||
                        c.name.toLowerCase().contains(q) ||
                        c.dialCode.contains(q) ||
                        c.isoCode.toLowerCase().contains(q);

                    if (!matchesQuery) return false;

                    if (selectedRegion == 'Tous') return true;
                    if (selectedRegion == 'Populaires ⭐') return c.isPopular;
                    return c.region == selectedRegion;
                  }).toList();

                  final regions = [
                    'Tous',
                    'Populaires ⭐',
                    'Afrique de l\'Ouest',
                    'Afrique Centrale',
                    'Maghreb',
                    'International',
                  ];

                  final popularShortcuts = supportedCountries
                      .where((c) => ['BF', 'CI', 'SN', 'ML', 'FR'].contains(c.isoCode))
                      .toList();

                  return SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(ctx).viewInsets.bottom,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 12),
                          // Drag handle
                          Container(
                            width: 48,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Header Title
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6D62FE).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.public_rounded,
                                    color: Color(0xFF6D62FE),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Sélectionnez votre pays',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF1E293B),
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      Text(
                                        '${supportedCountries.length} indicatifs disponibles',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 22),
                                  color: const Color(0xFF64748B),
                                  onPressed: () => Navigator.pop(ctx),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Search Field with clear action
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextField(
                              controller: searchController,
                              autofocus: false,
                              style: const TextStyle(fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Rechercher un pays, un indicatif (+226, BF...)',
                                hintStyle: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF94A3B8),
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                  color: Color(0xFF6D62FE),
                                ),
                                suffixIcon: searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.cancel_rounded, size: 18),
                                        color: const Color(0xFF94A3B8),
                                        onPressed: () {
                                          searchController.clear();
                                          setModalState(() => searchQuery = '');
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF6D62FE),
                                    width: 1.8,
                                  ),
                                ),
                              ),
                              onChanged: (val) {
                                setModalState(() => searchQuery = val);
                              },
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Region filter chips
                          SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: regions.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (context, idx) {
                                final region = regions[idx];
                                final isSel = selectedRegion == region;
                                return ChoiceChip(
                                  label: Text(region),
                                  selected: isSel,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setModalState(() => selectedRegion = region);
                                    }
                                  },
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                    color: isSel ? Colors.white : const Color(0xFF475569),
                                  ),
                                  selectedColor: const Color(0xFF6D62FE),
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: isSel
                                          ? const Color(0xFF6D62FE)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Popular Quick Selector Row (if no search query)
                          if (searchQuery.isEmpty && selectedRegion == 'Tous') ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  const Text(
                                    'Accès rapide :',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: popularShortcuts.map((c) {
                                          final isCur = c.dialCode == selectedCountry.dialCode;
                                          return Padding(
                                            padding: const EdgeInsets.only(right: 6),
                                            child: InkWell(
                                              onTap: () {
                                                onCountryChanged(c);
                                                Navigator.pop(ctx);
                                              },
                                              borderRadius: BorderRadius.circular(10),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isCur
                                                      ? const Color(0xFF6D62FE).withValues(alpha: 0.15)
                                                      : const Color(0xFFF1F5F9),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: isCur
                                                        ? const Color(0xFF6D62FE)
                                                        : const Color(0xFFE2E8F0),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text(c.flag, style: const TextStyle(fontSize: 14)),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      c.dialCode,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color: isCur
                                                            ? const Color(0xFF6D62FE)
                                                            : const Color(0xFF1E293B),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],

                          // Scrollable List of Countries
                          Expanded(
                            child: filtered.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.search_off_rounded,
                                            size: 44,
                                            color: Colors.grey.shade400,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            'Aucun pays trouvé pour "$searchQuery"',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF64748B),
                                              fontSize: 14,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 8),
                                          TextButton.icon(
                                            onPressed: () {
                                              searchController.clear();
                                              setModalState(() {
                                                searchQuery = '';
                                                selectedRegion = 'Tous';
                                              });
                                            },
                                            icon: const Icon(Icons.refresh_rounded, size: 16),
                                            label: const Text('Réinitialiser la recherche'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, __) => const Divider(
                                      height: 1,
                                      indent: 58,
                                      color: Color(0xFFF1F5F9),
                                    ),
                                    itemBuilder: (context, index) {
                                      final country = filtered[index];
                                      final isSelected = country.dialCode == selectedCountry.dialCode &&
                                          country.name == selectedCountry.name;

                                      return ListTile(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        selected: isSelected,
                                        selectedTileColor: const Color(0xFF6D62FE).withValues(alpha: 0.08),
                                        leading: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF8FAFC),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: isSelected
                                                  ? const Color(0xFF6D62FE).withValues(alpha: 0.3)
                                                  : const Color(0xFFE2E8F0),
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            country.flag,
                                            style: const TextStyle(fontSize: 22),
                                          ),
                                        ),
                                        title: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                country.name,
                                                style: TextStyle(
                                                  fontWeight: isSelected
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                  fontSize: 14,
                                                  color: const Color(0xFF1E293B),
                                                ),
                                              ),
                                            ),
                                            if (country.isPopular) ...[
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFFEF3C7),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'Populaire',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFFB45309),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                            ],
                                          ],
                                        ),
                                        subtitle: Text(
                                          '${country.region} • Ex: ${country.example.isNotEmpty ? country.example : "${country.minDigits} chiffres"}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? const Color(0xFF6D62FE).withValues(alpha: 0.15)
                                                    : const Color(0xFFF1F5F9),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                country.dialCode,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13,
                                                  color: isSelected
                                                      ? const Color(0xFF6D62FE)
                                                      : const Color(0xFF475569),
                                                ),
                                              ),
                                            ),
                                            if (isSelected) ...[
                                              const SizedBox(width: 8),
                                              const Icon(
                                                Icons.check_circle_rounded,
                                                color: Color(0xFF6D62FE),
                                                size: 20,
                                              ),
                                            ],
                                          ],
                                        ),
                                        onTap: () {
                                          onCountryChanged(country);
                                          Navigator.pop(ctx);
                                        },
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText ?? 'Numéro de téléphone',
        hintStyle: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 14,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: Color(0xFF6D62FE), width: 2),
        ),
        prefixIcon: Container(
          margin: const EdgeInsets.only(left: 6, right: 8, top: 5, bottom: 5),
          child: InkWell(
            onTap: () => _showCountryPicker(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedCountry.flag,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    selectedCountry.dialCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 20,
                    width: 1.2,
                    color: const Color(0xFFCBD5E1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      validator: (v) {
        if (customValidator != null) {
          final res = customValidator!(v);
          if (res != null) return res;
        }

        if (v == null || v.trim().isEmpty) {
          if (!isRequired) return null;
          return 'Le numéro de téléphone est obligatoire.';
        }
        final cleaned = v.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
        if (!RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
          return 'Veuillez saisir des chiffres uniquement.';
        }
        if (cleaned.length < selectedCountry.minDigits ||
            cleaned.length > selectedCountry.maxDigits) {
          return 'Numéro invalide pour ${selectedCountry.name} (${selectedCountry.minDigits} chiffres attendus).';
        }
        return null;
      },
    );
  }
}
