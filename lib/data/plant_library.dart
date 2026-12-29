enum LightNeed { low, medium, bright, sun }

/// A common houseplant with a sensible starting schedule.
class PlantSpecies {
  const PlantSpecies(
    this.id,
    this.latin,
    this.waterDays,
    this.feedDays,
    this.light, {
    required this.toxicToPets,
    required this.names,
  });

  final String id;
  final String latin;
  final int waterDays;
  final int feedDays;
  final LightNeed light;

  /// For cats and dogs, following the ASPCA plant lists.
  final bool toxicToPets;

  /// Common name by language code.
  final Map<String, String> names;

  String nameIn(String languageCode) => names[languageCode] ?? names['en']!;

  bool matches(String query) {
    final String q = query.trim().toLowerCase();
    return latin.toLowerCase().contains(q) ||
        names.values.any((String n) => n.toLowerCase().contains(q));
  }
}

PlantSpecies? speciesById(String? id) =>
    plantLibrary.where((PlantSpecies s) => s.id == id).firstOrNull;

const List<PlantSpecies> plantLibrary = <PlantSpecies>[
  PlantSpecies(
    'monstera',
    'Monstera deliciosa',
    7,
    30,
    LightNeed.bright,
    toxicToPets: true,
    names: {
      'en': 'Monstera',
      'ar': 'مونستيرا',
      'ku': 'مۆنستێرا',
      'es': 'Monstera',
      'pt': 'Costela-de-adão',
    },
  ),
  PlantSpecies(
    'snake',
    'Dracaena trifasciata',
    14,
    30,
    LightNeed.low,
    toxicToPets: true,
    names: {
      'en': 'Snake plant',
      'ar': 'نبات الثعبان',
      'ku': 'ڕووەکی مار',
      'es': 'Lengua de suegra',
      'pt': 'Espada-de-são-jorge',
    },
  ),
  PlantSpecies(
    'pothos',
    'Epipremnum aureum',
    7,
    30,
    LightNeed.low,
    toxicToPets: true,
    names: {
      'en': 'Pothos',
      'ar': 'بوتس',
      'ku': 'پۆتۆس',
      'es': 'Potos',
      'pt': 'Jiboia',
    },
  ),
  PlantSpecies(
    'peace_lily',
    'Spathiphyllum wallisii',
    7,
    42,
    LightNeed.medium,
    toxicToPets: true,
    names: {
      'en': 'Peace lily',
      'ar': 'زنبق السلام',
      'ku': 'زەنبەقی ئاشتی',
      'es': 'Espatifilo',
      'pt': 'Lírio-da-paz',
    },
  ),
  PlantSpecies(
    'spider',
    'Chlorophytum comosum',
    7,
    30,
    LightNeed.bright,
    toxicToPets: false,
    names: {
      'en': 'Spider plant',
      'ar': 'نبات العنكبوت',
      'ku': 'ڕووەکی جاڵجاڵۆکە',
      'es': 'Cinta',
      'pt': 'Clorofito',
    },
  ),
  PlantSpecies(
    'aloe',
    'Aloe vera',
    14,
    60,
    LightNeed.sun,
    toxicToPets: true,
    names: {
      'en': 'Aloe vera',
      'ar': 'ألوفيرا (الصبار)',
      'ku': 'ئالۆڤێرا',
      'es': 'Aloe vera',
      'pt': 'Babosa',
    },
  ),
  PlantSpecies(
    'zz',
    'Zamioculcas zamiifolia',
    14,
    60,
    LightNeed.low,
    toxicToPets: true,
    names: {
      'en': 'ZZ plant',
      'ar': 'زاميا',
      'ku': 'زامیا',
      'es': 'Zamioculca',
      'pt': 'Zamioculca',
    },
  ),
  PlantSpecies(
    'rubber',
    'Ficus elastica',
    10,
    30,
    LightNeed.bright,
    toxicToPets: true,
    names: {
      'en': 'Rubber plant',
      'ar': 'نبات المطاط',
      'ku': 'ڕووەکی لاستیک',
      'es': 'Árbol del caucho',
      'pt': 'Falsa-seringueira',
    },
  ),
  PlantSpecies(
    'fiddle',
    'Ficus lyrata',
    10,
    30,
    LightNeed.bright,
    toxicToPets: true,
    names: {
      'en': 'Fiddle leaf fig',
      'ar': 'فيكس ليراتا',
      'ku': 'فیکەس لیراتا',
      'es': 'Ficus lyrata',
      'pt': 'Ficus lyrata',
    },
  ),
  PlantSpecies(
    'jade',
    'Crassula ovata',
    14,
    60,
    LightNeed.sun,
    toxicToPets: true,
    names: {
      'en': 'Jade plant',
      'ar': 'نبات اليشم',
      'ku': 'ڕووەکی یەشم',
      'es': 'Árbol de jade',
      'pt': 'Planta-jade',
    },
  ),
  PlantSpecies(
    'boston_fern',
    'Nephrolepis exaltata',
    3,
    30,
    LightNeed.medium,
    toxicToPets: false,
    names: {
      'en': 'Boston fern',
      'ar': 'سرخس بوسطن',
      'ku': 'سەرخەسی بۆستن',
      'es': 'Helecho de Boston',
      'pt': 'Samambaia',
    },
  ),
  PlantSpecies(
    'calathea',
    'Goeppertia spp.',
    5,
    30,
    LightNeed.medium,
    toxicToPets: false,
    names: {
      'en': 'Calathea',
      'ar': 'كالاتيا',
      'ku': 'کالاتیا',
      'es': 'Calathea',
      'pt': 'Calatéia',
    },
  ),
  PlantSpecies(
    'prayer',
    'Maranta leuconeura',
    5,
    30,
    LightNeed.medium,
    toxicToPets: false,
    names: {
      'en': 'Prayer plant',
      'ar': 'مارانتا',
      'ku': 'مارانتا',
      'es': 'Maranta',
      'pt': 'Maranta',
    },
  ),
  PlantSpecies(
    'orchid',
    'Phalaenopsis spp.',
    7,
    14,
    LightNeed.bright,
    toxicToPets: false,
    names: {
      'en': 'Moth orchid',
      'ar': 'أوركيد',
      'ku': 'ئۆرکید',
      'es': 'Orquídea',
      'pt': 'Orquídea',
    },
  ),
  PlantSpecies(
    'ivy',
    'Hedera helix',
    5,
    30,
    LightNeed.medium,
    toxicToPets: true,
    names: {
      'en': 'English ivy',
      'ar': 'لبلاب',
      'ku': 'لاولاو',
      'es': 'Hiedra',
      'pt': 'Hera',
    },
  ),
  PlantSpecies(
    'dieffenbachia',
    'Dieffenbachia seguine',
    7,
    30,
    LightNeed.medium,
    toxicToPets: true,
    names: {
      'en': 'Dieffenbachia',
      'ar': 'ديفنباخيا',
      'ku': 'دیفنباخیا',
      'es': 'Dieffenbachia',
      'pt': 'Comigo-ninguém-pode',
    },
  ),
  PlantSpecies(
    'parlor_palm',
    'Chamaedorea elegans',
    7,
    60,
    LightNeed.medium,
    toxicToPets: false,
    names: {
      'en': 'Parlor palm',
      'ar': 'نخيل الصالون',
      'ku': 'دارخورمای ژوور',
      'es': 'Palma de salón',
      'pt': 'Palmeira-chamaedorea',
    },
  ),
  PlantSpecies(
    'haworthia',
    'Haworthiopsis attenuata',
    14,
    60,
    LightNeed.bright,
    toxicToPets: false,
    names: {
      'en': 'Haworthia',
      'ar': 'هاورثيا',
      'ku': 'هاوۆرسیا',
      'es': 'Haworthia',
      'pt': 'Haworthia',
    },
  ),
  PlantSpecies(
    'lavender',
    'Lavandula angustifolia',
    7,
    60,
    LightNeed.sun,
    toxicToPets: true,
    names: {
      'en': 'Lavender',
      'ar': 'خزامى',
      'ku': 'لاڤەندەر',
      'es': 'Lavanda',
      'pt': 'Lavanda',
    },
  ),
  PlantSpecies(
    'basil',
    'Ocimum basilicum',
    2,
    14,
    LightNeed.sun,
    toxicToPets: false,
    names: {
      'en': 'Basil',
      'ar': 'ريحان',
      'ku': 'ڕێحانە',
      'es': 'Albahaca',
      'pt': 'Manjericão',
    },
  ),
];
