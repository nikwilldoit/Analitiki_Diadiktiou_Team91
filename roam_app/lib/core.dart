part of 'main.dart';

class Palette {
  static const bg = Color(0xFF0B1320);
  static const surface = Color(0xFF101D2C);
  static const raised = Color(0xFF162536);
  static const outline = Color(0xFF27384A);
  static const white = Color(0xFFF4F8F9);
  static const muted = Color(0xFF92A7B7);
  static const mint = Color(0xFF62E8C1);
  static const purple = Color(0xFFAA9BFF);
  static const orange = Color(0xFFFFBF79);
  static const pink = Color(0xFFF18FB0);
  static const blue = Color(0xFF78BFFF);
}

enum Stamp { none, visited, wishlist, planned }

enum TravelVibe { adventure, culture, food, relaxing }

extension TravelVibeX on TravelVibe {
  String get label => switch (this) {
    TravelVibe.adventure => 'Adventure',
    TravelVibe.culture => 'Culture',
    TravelVibe.food => 'Foodie',
    TravelVibe.relaxing => 'Relax',
  };
  IconData get icon => switch (this) {
    TravelVibe.adventure => Icons.terrain_rounded,
    TravelVibe.culture => Icons.museum_rounded,
    TravelVibe.food => Icons.restaurant_rounded,
    TravelVibe.relaxing => Icons.spa_rounded,
  };
}

class Destination {
  final String id;
  final String city;
  String get countryId => id.split('-').first;
  final String country;
  final String region;
  final String flag;
  final String description;
  final String highlight;
  final String tip;
  final int flightEstimate;
  final int dailyEstimate;
  final double lon;
  final double lat;
  final TravelVibe vibe;
  final Color color;
  final List<String> activities;

  const Destination({
    required this.id,
    required this.city,
    required this.country,
    required this.region,
    required this.flag,
    required this.description,
    required this.highlight,
    required this.tip,
    required this.flightEstimate,
    required this.dailyEstimate,
    required this.lon,
    required this.lat,
    required this.vibe,
    required this.color,
    required this.activities,
  });
}

class TripPick {
  final Destination place;
  final int estimate;
  final int match;
  final String why;
  final List<String> reasons;
  final int preferenceFit;
  final int affordabilityFit;
  final int historyFit;
  const TripPick(this.place, this.estimate, this.match, this.why,
      {this.reasons = const [],
      this.preferenceFit = 0,
      this.affordabilityFit = 0,
      this.historyFit = 0});
}

class TravelPost {
  final String id;
  final String name;
  final String initials;
  final String city;
  final String title;
  final String body;
  final String tag;
  final String when;
  final int likes;
  final Color color;
  final int age;
  final int budget;
  final String category;
  final String tripDate;
  final int reviewRating;
  const TravelPost({required this.id, required this.name, required this.initials, required this.city, required this.title, required this.body, required this.tag, required this.when, required this.likes, required this.color, this.age = 25, this.budget = 800, this.category = 'Culture Lovers', this.tripDate = '2027-05-01', this.reviewRating = 0});
}

class DemoData {
  static const originalPlaces = <Destination>[
    Destination(id:'gr',city:'Athens',country:'Greece',region:'Europe',flag:'🇬🇷',description:'Ancient streets, sunlit terraces and island escapes.',highlight:'Sunsets & history',tip:'Explore Anafiotika early in the morning.',flightEstimate:40,dailyEstimate:68,lon:23.72,lat:37.98,vibe:TravelVibe.culture,color:Palette.orange,activities:['Acropolis at sunrise','Walk around Plaka','Rooftop dinner in Monastiraki']),
    Destination(id:'fr',city:'Paris',country:'France',region:'Europe',flag:'🇫🇷',description:'Art, hidden cafés and timeless neighbourhoods.',highlight:'Art & atmosphere',tip:'Book small museums in advance and walk the Marais.',flightEstimate:150,dailyEstimate:123,lon:2.35,lat:48.85,vibe:TravelVibe.culture,color:Palette.pink,activities:['Explore Le Marais','Picnic by the Seine','Visit Musée d’Orsay']),
    Destination(id:'it',city:'Rome',country:'Italy',region:'Europe',flag:'🇮🇹',description:'A living museum with unforgettable food.',highlight:'History & pasta',tip:'Visit Trastevere for an evening food walk.',flightEstimate:115,dailyEstimate:92,lon:12.50,lat:41.90,vibe:TravelVibe.food,color:Palette.orange,activities:['Roman Forum walk','Taste pasta in Trastevere','Watch sunset at Pincio']),
    Destination(id:'es',city:'Barcelona',country:'Spain',region:'Europe',flag:'🇪🇸',description:'Creative architecture meets Mediterranean days.',highlight:'Culture & coast',tip:'Reserve the Sagrada Família ahead of time.',flightEstimate:160,dailyEstimate:93,lon:2.17,lat:41.39,vibe:TravelVibe.culture,color:Palette.pink,activities:['Explore Park Güell','Beach afternoon','Discover the Gothic Quarter']),
    Destination(id:'pt',city:'Lisbon',country:'Portugal',region:'Europe',flag:'🇵🇹',description:'Golden-hour viewpoints, tiled streets and ocean air.',highlight:'Colorful city days',tip:'Ride a tram early before crowds arrive.',flightEstimate:190,dailyEstimate:77,lon:-9.14,lat:38.72,vibe:TravelVibe.food,color:Palette.orange,activities:['Alfama walking route','Try pastel de nata','Sunset at Miradouro da Graça']),
    Destination(id:'is',city:'Reykjavík',country:'Iceland',region:'Europe',flag:'🇮🇸',description:'Dramatic waterfalls, geothermal pools and wild landscapes.',highlight:'Wild nature',tip:'Weather changes fast—keep a flexible road-trip plan.',flightEstimate:330,dailyEstimate:186,lon:-21.94,lat:64.15,vibe:TravelVibe.adventure,color:Palette.blue,activities:['Golden Circle road trip','Soak in a hot spring','Look for northern lights']),
    Destination(id:'jp',city:'Kyoto',country:'Japan',region:'Asia',flag:'🇯🇵',description:'Tranquil temples and lantern-lit alleys.',highlight:'Calm & culture',tip:'Take the first train to Fushimi Inari.',flightEstimate:740,dailyEstimate:105,lon:135.77,lat:35.01,vibe:TravelVibe.culture,color:Palette.pink,activities:['Fushimi Inari hike','Tea ceremony','Wander Gion after sunset']),
    Destination(id:'th',city:'Chiang Mai',country:'Thailand',region:'Asia',flag:'🇹🇭',description:'Mountain adventures, markets and warm hospitality.',highlight:'Nature & food',tip:'Plan hikes around the seasonal air-quality conditions.',flightEstimate:670,dailyEstimate:48,lon:98.98,lat:18.79,vibe:TravelVibe.adventure,color:Palette.mint,activities:['Walk the old city','Visit a cooking class','Explore forest trails']),
    Destination(id:'vn',city:'Hanoi',country:'Vietnam',region:'Asia',flag:'🇻🇳',description:'Street food and vivid city energy.',highlight:'Street-food heaven',tip:'Try a guided local street-food walk.',flightEstimate:680,dailyEstimate:43,lon:105.83,lat:21.03,vibe:TravelVibe.food,color:Palette.orange,activities:['Old Quarter food crawl','Explore Hoan Kiem Lake','Day trip to Ninh Binh']),
    Destination(id:'ca',city:'Vancouver',country:'Canada',region:'Americas',flag:'🇨🇦',description:'Ocean-front city backed by vast mountains.',highlight:'Mountains & sea',tip:'Try the seawall by bicycle.',flightEstimate:820,dailyEstimate:155,lon:-123.12,lat:49.28,vibe:TravelVibe.adventure,color:Palette.blue,activities:['Cycle Stanley Park','Explore Granville Island','Hike in North Vancouver']),
    Destination(id:'us',city:'New York',country:'USA',region:'Americas',flag:'🇺🇸',description:'Iconic skyline, culture and neighbourhood discoveries.',highlight:'Big-city energy',tip:'Explore one neighbourhood at a time.',flightEstimate:640,dailyEstimate:205,lon:-74.0,lat:40.71,vibe:TravelVibe.culture,color:Palette.purple,activities:['Walk the High Line','Explore Brooklyn','Catch a sunset skyline view']),
    Destination(id:'ma',city:'Marrakech',country:'Morocco',region:'Africa',flag:'🇲🇦',description:'Vibrant markets, garden courtyards and nearby desert.',highlight:'Markets & desert',tip:'Explore the medina with a local guide.',flightEstimate:210,dailyEstimate:68,lon:-8.0,lat:31.63,vibe:TravelVibe.adventure,color:Palette.orange,activities:['Explore Jemaa el-Fnaa','Atlas Mountains day trip','Visit Majorelle Garden']),
    Destination(id:'no',city:'Bergen',country:'Norway',region:'Europe',flag:'🇳🇴',description:'Wooden harbour lanes surrounded by misty fjords.',highlight:'Fjords & hiking',tip:'Bring a light rain jacket even in summer.',flightEstimate:260,dailyEstimate:160,lon:5.32,lat:60.39,vibe:TravelVibe.adventure,color:Palette.blue,activities:['See Bryggen','Take a fjord cruise','Hike Mount Fløyen']),
    Destination(id:'id',city:'Denpasar',country:'Indonesia',region:'Asia',flag:'🇮🇩',description:'Rice terraces, surf spots and peaceful retreats.',highlight:'Island reset',tip:'Pick one region instead of crossing the island daily.',flightEstimate:690,dailyEstimate:75,lon:115.2167,lat:-8.65,vibe:TravelVibe.relaxing,color:Palette.mint,activities:['Ubud rice terraces','Watch the ocean sunset','Visit a waterfall']),
    Destination(id:'ch',city:'Lucerne',country:'Switzerland',region:'Europe',flag:'🇨🇭',description:'Lake views, alpine trains and snow-capped peaks.',highlight:'Alpine postcard',tip:'Rail passes can be worthwhile for multi-day trips.',flightEstimate:185,dailyEstimate:186,lon:8.31,lat:47.05,vibe:TravelVibe.relaxing,color:Palette.blue,activities:['Walk Chapel Bridge','Cruise Lake Lucerne','Explore Mount Pilatus']),
  ];

  static final places = <Destination>[...originalPlaces, ...ExtraData.places];

  static const posts = <TravelPost>[
    TravelPost(id:'p1',age:22,budget:850,category:'Backpackers',tripDate:'2027-04-15',name:'Sofia L.',initials:'SL',city:'Kyoto, Japan',title:'Kyoto on a student budget: what actually worked',body:'I spent five days exploring quieter neighbourhoods, temples and local food spots. The biggest saving was staying near a train line instead of in the busiest district. My favourite morning: the Fushimi Inari paths before 8 AM.',tag:'Budget tips',when:'2h ago',likes:84,color:Palette.purple),
    TravelPost(id:'p2',age:29,budget:1600,category:'Adventure Travelers',tripDate:'2027-06-10',name:'Alex M.',initials:'AM',city:'Reykjavík, Iceland',title:'Three things I wish I knew before a road trip',body:'Build a flexible itinerary, check road conditions and never underestimate the weather. Our favourite day was an unplanned stop at a quiet waterfall. Also: budget more for meals than you expect.',tag:'Travel story',when:'Yesterday',likes:56,color:Palette.blue),
    TravelPost(id:'p3',age:26,budget:600,category:'Solo Travelers',tripDate:'2027-05-20',name:'Maya T.',initials:'MT',city:'Lisbon, Portugal',title:'My favourite free viewpoints in Lisbon',body:'Miradouro da Graça at sunset, a slow walk through Alfama and the little streets near the castle made my trip. You can have a fantastic weekend without a packed schedule.',tag:'Hidden gems',when:'2 days ago',likes:121,color:Palette.orange),
    TravelPost(id:'p4',age:34,budget:750,category:'Food Lovers',tripDate:'2027-03-08',name:'Nikos P.',initials:'NP',city:'Rome, Italy',title:'A three-day Rome itinerary for food lovers',body:'Spend less time jumping between famous attractions and more time exploring each neighbourhood. Trastevere evenings were the highlight of our trip.',tag:'Itineraries',when:'4 days ago',likes:39,color:Palette.mint),
  ];
}

class RoamStore extends ChangeNotifier {
  final Map<String, Stamp> stamps = {
    'gr': Stamp.visited, 'fr': Stamp.visited, 'it': Stamp.visited,
    'es': Stamp.visited, 'pt': Stamp.visited, 'ca': Stamp.visited,
    'jp': Stamp.wishlist, 'is': Stamp.wishlist, 'id': Stamp.wishlist,
    'no': Stamp.wishlist, 'th': Stamp.planned,
  };
  final Set<String> likes = {};
  // Demo feedback for the travel recommender, separate from community likes.
  // +1 = more like this, -1 = not interested, 0 = no feedback.
  final Map<String, int> tripFeedback = {};
  final List<TravelPost> customPosts = [];
  int budget = 1100;
  int days = 6;
  String companions = 'Couple';
  String region = 'Anywhere';
  String season = 'Anytime';
  TravelVibe vibe = TravelVibe.adventure;
  bool generated = false;
  String hotel = 'Comfort';
  String accommodation = 'Hotel';
  String transport = 'Flight';
  String localTransport = 'Public transit';
  final Set<String> activities = {};
  final Set<String> travelCategories = {'Adventure Travelers'};
  String? targetId;
  DateTimeRange? tripDates, buddyDates;
  String profileName = 'Guest explorer';
  String email = '';
  String origin = 'Greece';
  String avatar = '🌍';
  String photoUrl = '';
  bool signedIn = false;
  final Map<String, SavedTrip> savedTrips = {};
  final Set<String> buddyRequests = {};
  void Function(int)? openTab;
  String buddyDestination = 'Any destination';
  int buddyRevision = 0;

  // --- MLP Recommendation Model ---
  RoamMlpModel? _mlpModel;
  bool get isMlpReady => _mlpModel != null;

  RoamStore() {
    loadMlpModel();
  }

  Future<void> loadMlpModel() async {
    if (_mlpModel != null) return;
    try {
      _mlpModel = await RoamMlpModel.loadFromAssets();
      notifyListeners();
    } catch (e) {
      debugPrint('ROAM MLP load failed, using rule-based fallback: $e');
    }
  }

  void setOption(String key, String value) {
    switch (key) {
      case 'hotel': hotel = value; break;
      case 'accommodation': accommodation = value; break;
      case 'transport': transport = value; break;
      case 'localTransport': localTransport = value; break;
    }
    notifyListeners();
  }
  void toggleActivity(String value) { if (!activities.add(value)) activities.remove(value); notifyListeners(); }
  void toggleCategory(String value) { if (!travelCategories.add(value)) travelCategories.remove(value); notifyListeners(); }
  void saveProfile(String name, String mail, String country, String image, String url, bool account) {
    profileName = name.trim().isEmpty ? 'Guest explorer' : name.trim(); email = mail.trim(); origin = country; avatar = image; photoUrl = url.trim(); signedIn = account; notifyListeners();
  }
  void signOut() { signedIn = false; profileName = 'Guest explorer'; email = ''; photoUrl = ''; avatar = '🌍'; notifyListeners(); }
  void planFor(Destination place) { targetId = place.id; region = place.region; generated = false; notifyListeners(); openTab?.call(2); }
  void clearTarget() { targetId = null; notifyListeners(); }
  void saveTrip(TripPick pick) {
    if (savedTrips.containsKey(pick.place.id)) { savedTrips.remove(pick.place.id); }
    else { savedTrips[pick.place.id] = SavedTrip(pick.place, pick.estimate, days, companions, accommodation, hotel, transport, localTransport, activities.toList(), season, tripDates); if(status(pick.place.id)!=Stamp.visited)setStamp(pick.place.id, Stamp.planned); }
    notifyListeners();
  }
  void removeSavedTrip(String id) { savedTrips.remove(id); notifyListeners(); }
  void toggleBuddy(String id) { if (!buddyRequests.add(id)) buddyRequests.remove(id); notifyListeners(); }
  void findBuddy(String city,{DateTimeRange? dates}) { buddyDestination = city; buddyDates=dates; buddyRevision++; notifyListeners(); openTab?.call(3); }
  int travelCost(Destination p) => (p.flightEstimate * (transport == 'Train / bus' ? .85 : transport == 'Road trip' ? .75 : 1.0)).round();
  int stayCost(Destination p) => (p.dailyEstimate * .55 * days * (accommodation == 'Hostel' ? .50 : accommodation == 'Apartment' ? .85 : accommodation == 'Resort' ? 1.5 : 1.0) * (hotel == 'Budget' ? .75 : hotel == 'Luxury' ? 1.65 : 1.0)).round();
  int otherCost(Destination p) => (p.dailyEstimate * .45 * days * (localTransport == 'Rental car' ? 1.45 : localTransport == 'Walking' ? .80 : 1.0)).round() + activities.length * 12 * days;
  int tripCost(Destination p) => travelCost(p) + stayCost(p) + otherCost(p);

  Stamp status(String id) => stamps[id.split('-').first] ?? Stamp.none;
  int get visitedCount => stamps.values.where((s) => s == Stamp.visited).length;
  int get wishedCount => stamps.values.where((s) => s == Stamp.wishlist).length;
  int get plannedCount => stamps.values.where((s) => s == Stamp.planned).length;
  int get continentsVisited => GeoWorld.countries.where((c) => status(c.id) == Stamp.visited).map((c) => c.continent).toSet().length;

  void setStamp(String id, Stamp stamp) {
    id = id.split('-').first;
    if (stamp == Stamp.none) { stamps.remove(id); } else { stamps[id] = stamp; }
    notifyListeners();
  }
  void setBudget(double value) { budget = value.round(); notifyListeners(); }
  void setDays(double value) { days = value.round(); if(tripDates!=null)tripDates=DateTimeRange(start:tripDates!.start,end:tripDates!.start.add(Duration(days:days-1))); notifyListeners(); }
  void setTripDates(DateTimeRange? range){tripDates=range;if(range!=null)days=range.duration.inDays+1;notifyListeners();}
  void setCompanions(String value) { companions = value; notifyListeners(); }
  void setRegion(String value) { region = value; targetId = null; notifyListeners(); }
  void setSeason(String value) { season = value; notifyListeners(); }
  void setVibe(TravelVibe value) { vibe = value; notifyListeners(); }
  void generate() { generated = true; notifyListeners(); }
  void editTrip() { generated = false; notifyListeners(); }
  void toggleLike(String id) { likes.contains(id) ? likes.remove(id) : likes.add(id); notifyListeners(); }
  void addPost(TravelPost post) { customPosts.insert(0, post); notifyListeners(); }

  void reactToTrip(String destinationId, bool interested) {
    final next = interested ? 1 : -1;
    // Repeat the action to undo it, just like a toggle in a prototype.
    if (tripFeedback[destinationId] == next) {
      tripFeedback.remove(destinationId);
    } else {
      tripFeedback[destinationId] = next;
    }
    notifyListeners();
  }

  void clearTripFeedback() {
    tripFeedback.clear();
    notifyListeners();
  }

  int get positiveTripSignals => tripFeedback.values.where((v) => v == 1).length;

  // Content-based profile derived from previous travels, saved places and
  // explicit thumbs-up actions.
  Map<TravelVibe, double> get inferredInterests {
    final scores = {for (final v in TravelVibe.values) v: 0.0};
    final countedCountries = <String>{};
    for (final place in DemoData.places) {
      final firstCity = countedCountries.add(place.countryId);
      if (firstCity && status(place.id) == Stamp.visited) scores[place.vibe] = scores[place.vibe]! + 1.0;
      if (firstCity && status(place.id) == Stamp.wishlist) scores[place.vibe] = scores[place.vibe]! + 1.5;
      if (firstCity && status(place.id) == Stamp.planned) scores[place.vibe] = scores[place.vibe]! + .8;
      if (tripFeedback[place.id] == 1) scores[place.vibe] = scores[place.vibe]! + 2.5;
      if (tripFeedback[place.id] == -1) scores[place.vibe] = scores[place.vibe]! - 1.0;
    }
    for (final category in travelCategories) { final v = categoryVibe(category); scores[v] = scores[v]! + 1.5; }
    return scores;
  }

  TravelVibe get topTravelInterest {
    final interest = inferredInterests;
    final sorted = TravelVibe.values.toList()
      ..sort((a, b) => interest[b]!.compareTo(interest[a]!));
    return sorted.first;
  }

  List<double> _buildMlpFeatures(Destination place, int estCost) {
    final model = _mlpModel!;
    final budgetRatio = budget > 0 ? estCost / budget : 1.0;
    final regionLower = place.region.toLowerCase();
    final vibeName = place.vibe.name.toLowerCase();
    final userVibe = vibe.name.toLowerCase();
    final seasonLower = season.toLowerCase();
    final companionsLower = companions.toLowerCase();
    final hotelLower = hotel.toLowerCase();
    final accLower = accommodation.toLowerCase();
    final transportLower = transport.toLowerCase();

    final raw = <String, double>{
      'budget': budget.toDouble(),
      'user_budget': budget.toDouble(),
      'days': days.toDouble(),
      'trip_days': days.toDouble(),
      'duration': days.toDouble(),
      'flight_estimate': place.flightEstimate.toDouble(),
      'daily_estimate': place.dailyEstimate.toDouble(),
      'estimated_cost': estCost.toDouble(),
      'budget_ratio': budgetRatio.clamp(0.0, 3.0),
      'within_budget': estCost <= budget ? 1.0 : 0.0,
      'lon': place.lon,
      'lat': place.lat,
      'visited_count': visitedCount.toDouble(),
      'wished_count': wishedCount.toDouble(),
      'vibe_match': place.vibe == vibe ? 1.0 : 0.0,
      'region_match': (region == 'Anywhere' || region == place.region) ? 1.0 : 0.0,
      'is_wishlisted': status(place.id) == Stamp.wishlist ? 1.0 : 0.0,
      'is_visited': status(place.id) == Stamp.visited ? 1.0 : 0.0,
      'user_feedback': (tripFeedback[place.id] ?? 0).toDouble(),
      'vibe_$userVibe': 1.0,
      'dest_vibe_$vibeName': 1.0,
      'region_$regionLower': 1.0,
      'season_$seasonLower': 1.0,
      'companions_$companionsLower': 1.0,
      'hotel_$hotelLower': 1.0,
      'accommodation_$accLower': 1.0,
      'transport_$transportLower': 1.0,
    };

    for (final act in activityOptions) {
      final key = act.toLowerCase().replaceAll(' ', '_');
      raw['activity_$key'] = activities.contains(act) ? 1.0 : 0.0;
    }

    return model.features.map((name) => raw[name] ?? 0.0).toList();
  }

  List<TripPick> get recommendations {
    final options = DemoData.places.where(
      (p) => (region == 'Anywhere' || p.region == region || (region == 'Americas' && p.region.endsWith('America')) || (region == 'North America' && p.region == 'Americas')) && (targetId == null || p.id == targetId) && tripFeedback[p.id] != -1 && (transport == 'Flight' || p.region == 'Europe'),
    ).toList();
    final seasonal = switch (season) {
      'Spring' => <String>{'jp','it','pt','es'},
      'Summer' => <String>{'gr','es','pt','id'},
      'Autumn' => <String>{'jp','fr','it','us'},
      'Winter' => <String>{'is','no','ch','th'},
      _ => <String>{},
    };
    final groupFit = switch (companions) {
      'Couple' => <String>{'fr','it','pt','id'},
      'Friends' => <String>{'es','us','th','gr'},
      'Family' => <String>{'ca','ch','gr','it'},
      _ => <String>{'jp','pt','vn','th'},
    };
    final history = inferredInterests;
    final maxHistory = history.values.fold<double>(1, (a, b) => math.max(a, b));
    final results = options.map((p) {
      final estimated = tripCost(p);
      final priceDifference = estimated - budget;
      final affordable = priceDifference <= 0;
      final vibeMatch = p.vibe == vibe;
      final wished = status(p.id) == Stamp.wishlist;
      final planned = status(p.id) == Stamp.planned;
      final visited = status(p.id) == Stamp.visited;
      final liked = tripFeedback[p.id] == 1;
      final historyScore = ((history[p.vibe]! / maxHistory) * 15).round().clamp(0, 15).toInt();
      final preferenceScore = vibeMatch ? 23 : 0;
      final affordabilityScore = affordable ? 16 : (10 - (priceDifference / 75).round()).clamp(0, 10).toInt();
      final savedScore = wished ? 15 : planned ? 7 : 0;
      final seasonalScore = seasonal.contains(p.countryId) ? 5 : 0;
      final companyScore = groupFit.contains(p.countryId) ? 5 : 0;
      final feedbackScore = liked ? 13 : 0;
      final repeatPenalty = visited ? 13 : 0;
      final activityFit = activities.where((a) => activityVibe(a) == p.vibe).length * 3;
      final ruleBasedScore = (34 + activityFit + preferenceScore + affordabilityScore + historyScore +
          savedScore + seasonalScore + companyScore + feedbackScore - repeatPenalty)
          .clamp(35, 98).toInt();

      int score;
      if (_mlpModel != null) {
        final features = _buildMlpFeatures(p, estimated);
        final mlpProb = _mlpModel!.predict(features).clamp(0.0, 1.0);
        final feedbackBonus = liked ? 0.08 : (visited ? -0.10 : 0.0);
        score = (((mlpProb + feedbackBonus).clamp(0.0, 1.0)) * 100).round().clamp(35, 98);
      } else {
        score = ruleBasedScore;
      }

      final reasons = <String>[];
      if (wished) reasons.add('On your dream list');
      if (planned) reasons.add('Already in your plans');
      if (liked) reasons.add('You asked for more like this');
      if (activityFit > 0) reasons.add('Fits selected activities');
      if (vibeMatch) reasons.add('Matches ${vibe.label.toLowerCase()}');
      if (historyScore >= 8) reasons.add('Inspired by your passport');
      if (affordable) reasons.add('Within your budget'); else reasons.add('Above your budget');
      if (seasonalScore > 0) reasons.add('Season fit');
      if (companyScore > 0) reasons.add('Good for ${companions.toLowerCase()}');
      if (reasons.isEmpty) reasons.add(p.highlight);
      final why = reasons.take(2).join(' · ');
      return TripPick(p, estimated, score, why,
        reasons: reasons,
        preferenceFit: preferenceScore,
        affordabilityFit: affordabilityScore,
        historyFit: historyScore);
    }).toList()
      ..sort((a, b) {
        final scoreOrder = b.match.compareTo(a.match);
        return scoreOrder != 0 ? scoreOrder : a.place.city.compareTo(b.place.city);
      });
    return results.take(5).toList();
  }
}

class RoamScope extends InheritedNotifier<RoamStore> {
  const RoamScope({super.key, required super.notifier, required super.child});
  static RoamStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RoamScope>();
    assert(scope != null, 'No RoamScope found');
    return scope!.notifier!;
  }
}