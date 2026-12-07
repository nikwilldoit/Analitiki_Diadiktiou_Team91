part of 'main.dart';

class TravelBuddy {
  final String id,name,city,country,category,about,start,end;
  final int age,budget;
  const TravelBuddy(this.id,this.name,this.city,this.country,this.category,this.about,this.start,this.end,this.age,this.budget);
}
const demoBuddies=<TravelBuddy>[
  TravelBuddy('b1','Elena','Kyoto','Japan','Culture Lovers','Temples, local markets and slow mornings. Looking for a travel partner for day trips.','2027-04-12','2027-04-23',24,1200),
  TravelBuddy('b2','Alex','Reykjavík','Iceland','Adventure Travelers','Flexible road trip with hikes and waterfalls. Happy to split rental costs.','2027-06-05','2027-06-16',28,1600),
  TravelBuddy('b3','Maya','Lisbon','Portugal','Solo Travelers','Weekend exploring viewpoints and cafés. Open to meeting for a day.','2027-05-18','2027-05-25',26,600),
  TravelBuddy('b4','Nikos','Rome','Italy','Food Lovers','Food markets, cooking classes and historic neighbourhoods.','2027-03-05','2027-03-12',32,850),
  TravelBuddy('b5','Lina','Bangkok','Thailand','Backpackers','Budget-friendly hostels and night markets.','2027-02-14','2027-02-25',23,900),
  TravelBuddy('b6','Sam','Bergen','Norway','Nature Lovers','Fjords and gentle hikes, with a flexible itinerary.','2027-07-01','2027-07-12',29,1400),
  TravelBuddy('b7','Ari','Paris','France','Luxury Travelers','Museums, dining and relaxed city walks.','2027-05-01','2027-05-08',37,2100),
  TravelBuddy('b8','Jamie','Tokyo','Japan','Food Lovers','Ramen, small cafés and train day trips.','2027-04-13','2027-04-26',25,1500),
  TravelBuddy('b9','Iris','Athens','Greece','Culture Lovers','Ancient sites, neighbourhood walks and local markets.','2027-04-04','2027-04-10',24,550),
  TravelBuddy('b10','Chris','Barcelona','Spain','Solo Travelers','Architecture, the coast and relaxed evenings.','2027-06-02','2027-06-10',27,950),
  TravelBuddy('b11','Lea','Chiang Mai','Thailand','Backpackers','Night markets and budget-friendly nature trips.','2027-02-20','2027-03-05',23,950),
  TravelBuddy('b12','Robin','Denpasar','Indonesia','Nature Lovers','Rice terraces and short day trips around Bali.','2027-07-12','2027-07-23',30,1300),
  TravelBuddy('b13','Eva','Porto','Portugal','Food Lovers','A weekend of food markets and riverside walks.','2027-05-21','2027-05-27',28,650),
  TravelBuddy('b14','Theo','Lucerne','Switzerland','Adventure Travelers','Lakeside walks and mountain excursions.','2027-06-15','2027-06-25',26,1800),
  TravelBuddy('b15','Jules','Montréal','Canada','Culture Lovers','Museums, cafés and neighbourhood festivals.','2027-07-03','2027-07-11',31,1600),
  TravelBuddy('b16','Amira','Marrakech','Morocco','Culture Lovers','Craft markets, gardens and relaxed guided walks.','2027-03-18','2027-03-25',25,750),
  TravelBuddy('b17','Drew','Hanoi','Vietnam','Backpackers','Street food and flexible budget adventures.','2027-04-09','2027-04-20',22,1050),
  TravelBuddy('b18','Taylor','Sydney','Australia','Nature Lovers','Coastal walks and harbour excursions.','2027-09-10','2027-09-20',33,2600),
];
String shortDate(DateTime d)=>'${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
Future<DateTimeRange?> pickTravelDates(BuildContext context,DateTimeRange? initial) async {
  return showDateRangePicker(context:context,firstDate:DateTime(2020),lastDate:DateTime(2040,12,31),initialDateRange:initial!=null && initial.end.isAfter(DateTime(2040,12,31))?null:initial);
}
class CommunityFilters extends StatelessWidget {
  final String destination,category,age;final int budget;final DateTimeRange? dates;
  final ValueChanged<String> onDestination,onCategory,onAge;final ValueChanged<int> onBudget;final ValueChanged<DateTimeRange?> onDates;final VoidCallback onReset;
  const CommunityFilters({super.key,required this.destination,required this.category,required this.age,required this.budget,required this.dates,required this.onDestination,required this.onCategory,required this.onAge,required this.onBudget,required this.onDates,required this.onReset});
  @override Widget build(BuildContext context)=>GlassCard(child:ExpansionTile(tilePadding:EdgeInsets.zero,childrenPadding:EdgeInsets.zero,title:const Text('Filter by travel preferences'),leading:const Icon(Icons.tune_rounded,color:Palette.mint),subtitle:Text('$destination · $category · ${budget==0?'Any budget':'Up to €$budget'}',style:const TextStyle(color:Palette.muted,fontSize:11)),children:[
    choiceField('Destination',destination,['Any destination',...ExtraData.countries,...(DemoData.places.map((p)=>p.city).toSet().toList()..sort())],onDestination),const SizedBox(height:10),
    choiceField('Travel category',category,['All categories',...travelCategories],onCategory),const SizedBox(height:10),
    choiceField('Age range',age,['All ages','18–25','26–35','36+'],onAge),const SizedBox(height:10),
    choiceField('Maximum budget',budget==0?'Any budget':'€$budget',['Any budget','€600','€900','€1200','€1600','€2200','€3500'],(v)=>onBudget(v=='Any budget'?0:int.parse(v.substring(1)))),const SizedBox(height:8),
    OutlinedButton.icon(onPressed:()async{final picked=await pickTravelDates(context,dates);if(picked!=null)onDates(picked);},icon:const Icon(Icons.date_range),label:Text(dates==null?'Select trip dates':'${shortDate(dates!.start)} – ${shortDate(dates!.end)}')),
    if(dates!=null)TextButton(onPressed:()=>onDates(null),child:const Text('Clear dates')),
    TextButton(onPressed:onReset,child:const Text('Reset filters')),
  ]));
}
bool ageMatches(int age,String filter)=>switch(filter){'18–25'=>age>=18&&age<=25,'26–35'=>age>=26&&age<=35,'36+'=>age>=36,_=>true};
bool datesMatch(String start,String end,DateTimeRange? dates){if(dates==null)return true;final a=DateTime.tryParse(start),b=DateTime.tryParse(end);return a!=null&&b!=null&&!b.isBefore(dates.start)&&!a.isAfter(dates.end);}
class BuddyCard extends StatelessWidget {
  final TravelBuddy buddy;const BuddyCard({super.key,required this.buddy});
  @override Widget build(BuildContext context){final store=RoamScope.of(context);final requested=store.buddyRequests.contains(buddy.id);final match=store.travelCategories.contains(buddy.category);return GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[CircleAvatar(backgroundColor:Palette.purple.withOpacity(.2),child:Text(buddy.name[0],style:const TextStyle(color:Palette.purple))),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${buddy.name}, ${buddy.age}',style:Theme.of(context).textTheme.titleMedium),Text('${buddy.city}, ${buddy.country}',style:const TextStyle(color:Palette.muted))])),if(match)const Pill(text:'Shared interest',selected:true)]),const SizedBox(height:12),
    Text(buddy.about,style:const TextStyle(color:Palette.white,height:1.4)),const SizedBox(height:10),Wrap(spacing:6,runSpacing:6,children:[Pill(text:buddy.category,color:Palette.purple,selected:true),Pill(text:'€${buddy.budget} budget')]),const SizedBox(height:8),Text('${buddy.start} – ${buddy.end}',style:const TextStyle(color:Palette.muted,fontSize:11)),const SizedBox(height:12),
    ActionButton(text:requested?'Withdraw demo request':'Request to travel together',icon:requested?Icons.check_circle_outline:Icons.person_add_alt_1,filled:!requested,onTap:()=>store.toggleBuddy(buddy.id)),
  ]));}
}
