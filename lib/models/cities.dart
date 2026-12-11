class City {
  final String tz;
  final String ar;
  final String en;
  const City(this.tz, this.ar, this.en);
  String name(bool isAr) => isAr ? ar : en;
}

const allCities = <City>[
  City('Asia/Baghdad', 'بغداد', 'Baghdad'),
  City('Asia/Riyadh', 'الرياض', 'Riyadh'),
  City('Asia/Riyadh', 'مكة', 'Mecca'),
  City('Asia/Dubai', 'دبي', 'Dubai'),
  City('Asia/Qatar', 'الدوحة', 'Doha'),
  City('Asia/Kuwait', 'الكويت', 'Kuwait'),
  City('Asia/Amman', 'عمّان', 'Amman'),
  City('Asia/Beirut', 'بيروت', 'Beirut'),
  City('Asia/Damascus', 'دمشق', 'Damascus'),
  City('Asia/Tehran', 'طهران', 'Tehran'),
  City('Europe/Istanbul', 'إسطنبول', 'Istanbul'),
  City('Africa/Cairo', 'القاهرة', 'Cairo'),
  City('Africa/Casablanca', 'الدار البيضاء', 'Casablanca'),
  City('Europe/London', 'لندن', 'London'),
  City('Europe/Paris', 'باريس', 'Paris'),
  City('Europe/Berlin', 'برلين', 'Berlin'),
  City('Europe/Stockholm', 'ستوكهولم', 'Stockholm'),
  City('Europe/Moscow', 'موسكو', 'Moscow'),
  City('America/New_York', 'نيويورك', 'New York'),
  City('America/Chicago', 'شيكاغو', 'Chicago'),
  City('America/Detroit', 'ديترويت', 'Detroit'),
  City('America/Los_Angeles', 'لوس أنجلوس', 'Los Angeles'),
  City('America/Toronto', 'تورنتو', 'Toronto'),
  City('America/Sao_Paulo', 'ساو باولو', 'São Paulo'),
  City('Asia/Karachi', 'كراتشي', 'Karachi'),
  City('Asia/Kolkata', 'دلهي', 'Delhi'),
  City('Asia/Kuala_Lumpur', 'كوالالمبور', 'Kuala Lumpur'),
  City('Asia/Shanghai', 'بكين', 'Beijing'),
  City('Asia/Seoul', 'سيول', 'Seoul'),
  City('Asia/Tokyo', 'طوكيو', 'Tokyo'),
  City('Australia/Sydney', 'سيدني', 'Sydney'),
];

City cityByName(String en) => allCities.firstWhere((c) => c.en == en, orElse: () => allCities.first);
