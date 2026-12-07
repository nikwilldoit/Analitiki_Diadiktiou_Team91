part of 'main.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String query = '';
  String region = 'All';
  bool dreamOnly = false;

  @override
  Widget build(BuildContext context) {
    final store=RoamScope.of(context);
    final list=DemoData.places.where((p){
      final matches=p.city.toLowerCase().contains(query.toLowerCase()) || p.country.toLowerCase().contains(query.toLowerCase()) || p.highlight.toLowerCase().contains(query.toLowerCase());
      return matches && (region=='All'||p.region==region||(region=='Americas'&&p.region.endsWith('America'))) && (!dreamOnly||store.status(p.id)==Stamp.wishlist);
    }).toList();
    return PageFrame(children:[
      const SectionHeading(label:'EXPLORE THE WORLD',title:'Discover destinations',subtitle:'Browse cities, sights and local experiences. Save places you love; use Plan trip when you are ready to organise a journey.'),
      const SizedBox(height:20),
      TextField(
        onChanged:(v)=>setState(()=>query=v),
        style:const TextStyle(color:Palette.white,fontSize:13),
        decoration:InputDecoration(
          hintText:'Search cities, countries, vibes...',hintStyle:const TextStyle(color:Palette.muted,fontSize:12),
          prefixIcon:const Icon(Icons.search_rounded,color:Palette.mint),
          filled:true,fillColor:Palette.surface,
          contentPadding:const EdgeInsets.symmetric(vertical:17,horizontal:13),
          border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:const BorderSide(color:Palette.outline)),
          enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:const BorderSide(color:Palette.outline)),
        ),
      ),
      const SizedBox(height:14),
      SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['All','Europe','Asia','Americas','Africa','Oceania'].map((r)=>Padding(padding:const EdgeInsets.only(right:8),child:Pill(text:r,selected:region==r,onTap:()=>setState(()=>region=r)))).toList())),
      const SizedBox(height:14),
      Row(children:[
        const Icon(Icons.favorite_rounded,color:Palette.purple,size:18),
        const SizedBox(width:8),
        const Expanded(child:Text('My dream list only',style:TextStyle(fontSize:12.5,fontWeight:FontWeight.w600))),
        Switch(value:dreamOnly,activeColor:Palette.mint,onChanged:(v)=>setState(()=>dreamOnly=v)),
      ]),
      const SizedBox(height:14),
      Row(children:[Expanded(child:Text(dreamOnly?'Your dream destinations':'Explore destinations',style:Theme.of(context).textTheme.titleLarge)),Text('${list.length} places',style:const TextStyle(color:Palette.muted,fontSize:11))]),
      const SizedBox(height:13),
      if(list.isEmpty) const GlassCard(child:Column(children:[Icon(Icons.travel_explore_rounded,size:32,color:Palette.muted),SizedBox(height:9),Text('No destinations found',style:TextStyle(fontWeight:FontWeight.w600)),SizedBox(height:4),Text('Try another region or clear your search.',style:TextStyle(color:Palette.muted,fontSize:11))])),
      ...list.map((p)=>Padding(padding:const EdgeInsets.only(bottom:10),child:PlaceCard(place:p))),

    ]);
  }
}
