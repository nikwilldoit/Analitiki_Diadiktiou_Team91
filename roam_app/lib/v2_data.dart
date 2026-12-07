part of 'main.dart';

const travelCategories = ['Solo Travelers','Adventure Travelers','Food Lovers','Backpackers','Nature Lovers','Culture Lovers','Luxury Travelers'];
const activityOptions = ['Hiking','Museums','Local food','Beach','Nightlife','Shopping','Nature','Wellness'];
const regionOptions = ['Anywhere','Europe','Asia','Americas','North America','South America','Africa','Oceania'];
TravelVibe categoryVibe(String value) => switch(value) {
  'Adventure Travelers' || 'Backpackers' || 'Nature Lovers' => TravelVibe.adventure,
  'Food Lovers' => TravelVibe.food,
  'Luxury Travelers' => TravelVibe.relaxing,
  _ => TravelVibe.culture,
};
TravelVibe activityVibe(String value) => switch(value) {
  'Hiking' || 'Nature' => TravelVibe.adventure,
  'Local food' || 'Nightlife' => TravelVibe.food,
  'Beach' || 'Wellness' => TravelVibe.relaxing,
  _ => TravelVibe.culture,
};
class SavedTrip {
  final Destination place;
  final int cost, days;
  final String companions, accommodation, hotel, transport, localTransport, season;
  final List<String> activities;
  final DateTimeRange? dates;
  const SavedTrip(this.place,this.cost,this.days,this.companions,this.accommodation,this.hotel,this.transport,this.localTransport,this.activities,this.season,this.dates);
}
class ExtraData {
  static Destination _d(String id,String city,String country,String region,String flag,double lon,double lat,TravelVibe vibe,int travel,int daily,String desc,String highlight,List<String> acts,String tip) => Destination(id:id,city:city,country:country,region:region,flag:flag,description:desc,highlight:highlight,tip:tip,flightEstimate:travel,dailyEstimate:daily,lon:lon,lat:lat,vibe:vibe,color: vibe==TravelVibe.adventure?Palette.blue:vibe==TravelVibe.food?Palette.orange:vibe==TravelVibe.culture?Palette.purple:Palette.mint,activities:acts);
  static final places = <Destination>[
    _d('gr-thessaloniki','Thessaloniki','Greece','Europe','🇬🇷',22.94,40.64,TravelVibe.food,40,65,'Waterfront walks, Byzantine monuments and a lively food scene.','Food & waterfront',['White Tower','Ano Poli','Modiano Market'],'Try bougatsa for breakfast.'),
    _d('gr-chania','Chania','Greece','Europe','🇬🇷',24.02,35.51,TravelVibe.relaxing,95,85,'A Venetian harbour and Cretan beaches.','Coastal escape',['Old Venetian Harbour','Balos lagoon','Local Cretan tavernas'],'Rent a car only if exploring outside the city.'),
    _d('fr-lyon','Lyon','France','Europe','🇫🇷',4.84,45.76,TravelVibe.food,180,102,'Riverside neighbourhoods and a remarkable culinary heritage.','French gastronomy',['Vieux Lyon','Fourvière','Les Halles Paul Bocuse'],'Try a traditional bouchon.'),
    _d('fr-nice','Nice','France','Europe','🇫🇷',7.26,43.70,TravelVibe.relaxing,185,120,'Mediterranean seafront and colourful old streets.','Riviera days',['Promenade des Anglais','Castle Hill','Cours Saleya market'],'Explore coastal villages by train.'),
    _d('it-florence','Florence','Italy','Europe','🇮🇹',11.26,43.77,TravelVibe.culture,145,100,'Renaissance art and Tuscan streets.','Art & architecture',['Uffizi Gallery','Duomo','Piazzale Michelangelo'],'Book the Uffizi before visiting.'),
    _d('it-naples','Naples','Italy','Europe','🇮🇹',14.27,40.85,TravelVibe.food,120,78,'Historic streets, pizza and views of Vesuvius.','Pizza & history',['Spaccanapoli','National Archaeological Museum','Pompeii day trip'],'Try a local pizzeria in the historic centre.'),
    _d('es-madrid','Madrid','Spain','Europe','🇪🇸',-3.70,40.42,TravelVibe.culture,170,95,'World-class galleries and energetic neighbourhoods.','Museums & tapas',['Prado Museum','Retiro Park','Mercado de San Miguel'],'Enjoy tapas away from the busiest squares.'),
    _d('es-seville','Seville','Spain','Europe','🇪🇸',-5.98,37.39,TravelVibe.culture,205,83,'Andalusian courtyards, flamenco and orange trees.','Andalusian culture',['Royal Alcázar','Plaza de España','Triana'],'Reserve monuments and avoid midday heat in summer.'),
    _d('pt-porto','Porto','Portugal','Europe','🇵🇹',-8.61,41.15,TravelVibe.food,200,76,'A hilly riverside city with blue tiles and cafés.','Riverside flavours',['Ribeira','Dom Luís I Bridge','Bolhão Market'],'Cross to Gaia for the sunset.'),
    _d('is-akureyri','Akureyri','Iceland','Europe','🇮🇸',-18.09,65.68,TravelVibe.adventure,420,145,'A northern gateway to Icelandic landscapes.','Northern nature',['Botanical Garden','Goðafoss','Whale watching nearby'],'Check road conditions before excursions.'),
    _d('jp-tokyo','Tokyo','Japan','Asia','🇯🇵',139.69,35.68,TravelVibe.culture,800,115,'Modern districts, quiet shrines and excellent food.','Urban culture',['Sensō-ji','Shibuya','Meiji Shrine'],'Use the rail network and explore one district at a time.'),
    _d('jp-osaka','Osaka','Japan','Asia','🇯🇵',135.50,34.69,TravelVibe.food,780,95,'A relaxed metropolis celebrated for street food.','Street food',['Dōtonbori','Osaka Castle','Kuromon Market'],'Try takoyaki and okonomiyaki.'),
    _d('th-bangkok','Bangkok','Thailand','Asia','🇹🇭',100.50,13.75,TravelVibe.food,640,56,'Grand temples, river boats and bustling markets.','Temples & markets',['Grand Palace','Wat Arun','Chatuchak Market'],'Use public transport or river boats.'),
    _d('th-phuket','Phuket','Thailand','Asia','🇹🇭',98.39,7.88,TravelVibe.relaxing,700,82,'Tropical beaches and colourful old-town streets.','Beach escape',['Old Phuket Town','Kata Beach','Boat excursion'],'Choose your beach base before booking.'),
    _d('vn-hochiminh','Ho Chi Minh City','Vietnam','Asia','🇻🇳',106.63,10.82,TravelVibe.food,690,46,'Bustling markets and a rich coffee culture.','Markets & food',['Ben Thanh Market','War Remnants Museum','Street-food walk'],'Explore local cafés in District 3.'),
    _d('vn-danang','Da Nang','Vietnam','Asia','🇻🇳',108.20,16.05,TravelVibe.relaxing,720,52,'A coastal city near mountains and heritage towns.','Coastal adventures',['My Khe Beach','Marble Mountains','Hội An day trip'],'Choose a base near the beach or river.'),
    _d('ca-montreal','Montréal','Canada','Americas','🇨🇦',-73.57,45.50,TravelVibe.culture,650,126,'European-inspired streets and vibrant neighbourhoods.','Culture & cafés',['Old Montréal','Mount Royal','Jean-Talon Market'],'Explore on foot or by metro.'),
    _d('ca-toronto','Toronto','Canada','Americas','🇨🇦',-79.38,43.65,TravelVibe.culture,680,145,'A multicultural city on Lake Ontario.','City exploration',['CN Tower','Kensington Market','Toronto Islands'],'Take a ferry on a clear day.'),
    _d('us-chicago','Chicago','USA','Americas','🇺🇸',-87.63,41.88,TravelVibe.culture,700,158,'Architecture, museums and lakefront parks.','Architecture & art',['Millennium Park','Art Institute','Architecture river tour'],'Walk the lakefront in good weather.'),
    _d('us-sanfrancisco','San Francisco','USA','Americas','🇺🇸',-122.42,37.77,TravelVibe.adventure,880,190,'Hilly streets, bayside walks and coastal scenery.','Coast & city',['Golden Gate Bridge','Presidio','Ferry Building'],'Bring layers for changing temperatures.'),
    _d('ma-fes','Fes','Morocco','Africa','🇲🇦',-5.00,34.04,TravelVibe.culture,205,53,'Historic medina lanes and traditional crafts.','Heritage',['Fes el Bali','Bou Inania Madrasa','Craft workshops'],'Arrange a reputable local guide.'),
    _d('ma-essaouira','Essaouira','Morocco','Africa','🇲🇦',-9.77,31.51,TravelVibe.relaxing,245,65,'Atlantic winds and a peaceful walled medina.','Ocean escape',['Medina','Fishing harbour','Beach walk'],'Enjoy the fresh seafood near the harbour.'),
    _d('no-oslo','Oslo','Norway','Europe','🇳🇴',10.75,59.91,TravelVibe.culture,240,165,'Waterfront architecture, museums and forest paths.','Nordic culture',['Opera House','MUNCH','Vigeland Park'],'Use transit to reach nearby forests.'),
    _d('id-jakarta','Jakarta','Indonesia','Asia','🇮🇩',106.85,-6.21,TravelVibe.food,690,54,'A lively metropolis with diverse food and history.','Markets & history',['Kota Tua','National Monument','Local food markets'],'Plan extra time for local traffic.'),
    _d('ch-zurich','Zürich','Switzerland','Europe','🇨🇭',8.54,47.37,TravelVibe.culture,180,195,'Lakefront promenades and a historic old town.','Lakes & culture',['Altstadt','Lake Zürich','Kunsthaus'],'Use trains for day trips.'),
    _d('deu-berlin','Berlin','Germany','Europe','🇩🇪',13.40,52.52,TravelVibe.culture,150,95,'Layered history, galleries and independent neighbourhoods.','Art & history',['Museum Island','Brandenburg Gate','East Side Gallery'],'Explore neighbourhoods by transit.'),
    _d('deu-munich','Munich','Germany','Europe','🇩🇪',11.58,48.14,TravelVibe.culture,160,120,'Bavarian history and nearby Alpine landscapes.','Culture & parks',['Marienplatz','English Garden','Deutsches Museum'],'Try a regional food market.'),
    _d('gbr-london','London','United Kingdom','Europe','🇬🇧',-.13,51.51,TravelVibe.culture,210,170,'Historic landmarks and diverse creative districts.','Museums & theatre',['British Museum','South Bank','Borough Market'],'Many major museums offer free general admission.'),
    _d('gbr-edinburgh','Edinburgh','United Kingdom','Europe','🇬🇧',-3.19,55.95,TravelVibe.adventure,245,125,'A dramatic old town surrounded by hills.','Castle & hills',['Edinburgh Castle','Arthur’s Seat','Royal Mile'],'Wear shoes suitable for steep streets.'),
    _d('aus-sydney','Sydney','Australia','Oceania','🇦🇺',151.21,-33.87,TravelVibe.relaxing,1100,155,'Harbour scenery and ocean beaches.','Coastal city',['Opera House','Bondi Beach','Harbour ferry'],'Walk the coastal path in good weather.'),
    _d('aus-melbourne','Melbourne','Australia','Oceania','🇦🇺',144.96,-37.81,TravelVibe.food,1120,145,'Laneway cafés and a strong arts scene.','Coffee & culture',['Queen Victoria Market','NGV','Royal Botanic Gardens'],'Explore the laneways on foot.'),
    _d('bra-rio','Rio de Janeiro','Brazil','South America','🇧🇷',-43.17,-22.91,TravelVibe.adventure,850,92,'Mountains and beaches frame a vibrant city.','Nature & coast',['Sugarloaf Mountain','Christ the Redeemer','Copacabana'],'Use reputable transport and local guidance.'),
    _d('bra-saopaulo','São Paulo','Brazil','South America','🇧🇷',-46.63,-23.55,TravelVibe.food,820,85,'A vast multicultural city with excellent gastronomy.','Food & art',['MASP','Ibirapuera Park','Municipal Market'],'Explore a few neighbourhoods per day.'),
    _d('zaf-capetown','Cape Town','South Africa','Africa','🇿🇦',18.42,-33.92,TravelVibe.adventure,750,95,'A dramatic mountain backdrop and Atlantic coastline.','Mountain & ocean',['Table Mountain','V&A Waterfront','Kirstenbosch'],'Check weather and use reputable local transport.'),
    _d('zaf-johannesburg','Johannesburg','South Africa','Africa','🇿🇦',28.04,-26.20,TravelVibe.culture,720,85,'A major cultural and historical centre.','History & art',['Apartheid Museum','Constitution Hill','Maboneng'],'Plan routes and use reputable transport.'),
  ];
  static List<Destination> forCountry(String country) => DemoData.places.where((p)=>p.countryId==country).toList();
  static List<String> get countries => DemoData.places.map((p)=>p.country).toSet().toList()..sort();
  static List<String> cities(String country) => DemoData.places.where((p)=>p.country==country).map((p)=>p.city).toSet().toList()..sort();
  static String bestSeason(Destination p) => switch(p.countryId) {
    'is' || 'no' => 'June – August (long daylight)',
    'jp' => 'March – May or October – November',
    'th' => 'November – February (generally cooler)',
    'vn' => 'Varies by region; spring is a useful starting point',
    'id' => 'May – September (generally drier in Bali)',
    'aus' => 'March – May or September – November',
    'bra' || 'zaf' => 'Shoulder seasons; check the local climate',
    'ca' || 'us' => 'May – September (varies by city)',
    _ => 'April – June or September – October',
  };
}

