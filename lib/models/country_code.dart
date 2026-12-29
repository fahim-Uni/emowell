class CountryCode {
  final String name;
  final String flag;
  final String dialCode;

  const CountryCode({
    required this.name,
    required this.flag,
    required this.dialCode,
  });
}

class CountryCodes {
  CountryCodes._();

  static const List<CountryCode> all = [
    CountryCode(name: 'United States', flag: '🇺🇸', dialCode: '+1'),
    CountryCode(name: 'Canada', flag: '🇨🇦', dialCode: '+1'),
    CountryCode(name: 'United Kingdom', flag: '🇬🇧', dialCode: '+44'),
    CountryCode(name: 'Australia', flag: '🇦🇺', dialCode: '+61'),
    CountryCode(name: 'India', flag: '🇮🇳', dialCode: '+91'),
    CountryCode(name: 'Pakistan', flag: '🇵🇰', dialCode: '+92'),
    CountryCode(name: 'Bangladesh', flag: '🇧🇩', dialCode: '+880'),
    CountryCode(name: 'Sri Lanka', flag: '🇱🇰', dialCode: '+94'),
    CountryCode(name: 'Nigeria', flag: '🇳🇬', dialCode: '+234'),
    CountryCode(name: 'South Africa', flag: '🇿🇦', dialCode: '+27'),
    CountryCode(name: 'Kenya', flag: '🇰🇪', dialCode: '+254'),
    CountryCode(name: 'Egypt', flag: '🇪🇬', dialCode: '+20'),
    CountryCode(name: 'Germany', flag: '🇩🇪', dialCode: '+49'),
    CountryCode(name: 'France', flag: '🇫🇷', dialCode: '+33'),
    CountryCode(name: 'Saudi Arabia', flag: '🇸🇦', dialCode: '+966'),
    CountryCode(name: 'United Arab Emirates', flag: '🇦🇪', dialCode: '+971'),
    CountryCode(name: 'Singapore', flag: '🇸🇬', dialCode: '+65'),
    CountryCode(name: 'Malaysia', flag: '🇲🇾', dialCode: '+60'),
    CountryCode(name: 'Indonesia', flag: '🇮🇩', dialCode: '+62'),
    CountryCode(name: 'Philippines', flag: '🇵🇭', dialCode: '+63'),
    CountryCode(name: 'Brazil', flag: '🇧🇷', dialCode: '+55'),
  ];
}