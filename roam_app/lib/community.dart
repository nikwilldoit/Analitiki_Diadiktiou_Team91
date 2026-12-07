part of 'main.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});
  @override
  State<CommunityScreen> createState()=>_CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String filter='All',destination='Any destination',category='All categories',age='All ages';
  int budget=0, revision=0;
  DateTimeRange? dates;
  bool buddies=false;
  @override void didChangeDependencies(){super.didChangeDependencies();final store=RoamScope.of(context);if(revision!=store.buddyRevision){revision=store.buddyRevision;buddies=true;destination=store.buddyDestination;category='All categories';age='All ages';budget=0;dates=store.buddyDates;}}
  bool _destinationMatches(String location)=>destination=='Any destination'||location.toLowerCase().contains(destination.toLowerCase());
  void _reset()=>setState((){filter='All';destination='Any destination';category='All categories';age='All ages';budget=0;dates=null;});
  @override Widget build(BuildContext context){
    final store=RoamScope.of(context);
    final posts=[...store.customPosts,...DemoData.posts].where((p)=>(filter=='All'||p.tag==filter)&&_destinationMatches(p.city)&&(category=='All categories'||p.category==category)&&ageMatches(p.age,age)&&(budget==0||p.budget<=budget)&&datesMatch(p.tripDate,p.tripDate,dates)).toList();
    final matches=demoBuddies.where((p)=>_destinationMatches('${p.city}, ${p.country}')&&(category=='All categories'||p.category==category)&&ageMatches(p.age,age)&&(budget==0||p.budget<=budget)&&datesMatch(p.start,p.end,dates)).toList()..sort((a,b)=>(store.travelCategories.contains(b.category)?1:0).compareTo(store.travelCategories.contains(a.category)?1:0));
    return PageFrame(children:[
      SectionHeading(label:'TRAVEL COMMUNITY',title:'Better together.',subtitle:'Explore first-hand travel stories or find someone to share your next adventure.',trailing:IconButton.filledTonal(onPressed:()=>_compose(context),tooltip:'Share a story',icon:const Icon(Icons.edit_rounded,color:Palette.mint))),
      const SizedBox(height:18),Row(children:[Expanded(child:ActionButton(text:'Stories',icon:Icons.forum_outlined,filled:!buddies,onTap:()=>setState(()=>buddies=false))),const SizedBox(width:8),Expanded(child:ActionButton(text:'Travel buddies',icon:Icons.groups_outlined,filled:buddies,onTap:()=>setState(()=>buddies=true)))]),const SizedBox(height:15),
      CommunityFilters(destination:destination,category:category,age:age,budget:budget,dates:dates,onDestination:(v)=>setState(()=>destination=v),onCategory:(v)=>setState(()=>category=v),onAge:(v)=>setState(()=>age=v),onBudget:(v)=>setState(()=>budget=v),onDates:(v){if(mounted)setState(()=>dates=v);},onReset:_reset),
      const SizedBox(height:16),
      if(buddies)...[
        Text('Find a travel buddy',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:6),const Text('Demo profiles are ranked by shared interests. Use filters to match destination, dates and budget.',style:TextStyle(color:Palette.muted,fontSize:12)),const SizedBox(height:12),
        if(matches.isEmpty)const GlassCard(child:Text('No matching travellers in this demo. Try other dates or clear filters.')),
        ...matches.map((p)=>Padding(padding:const EdgeInsets.only(bottom:12),child:BuddyCard(buddy:p))),
      ]else...[
        SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['All','Budget tips','Travel story','Hidden gems','Itineraries','Destination review'].map((v)=>Padding(padding:const EdgeInsets.only(right:8),child:Pill(text:v,color:Palette.purple,selected:filter==v,onTap:()=>setState(()=>filter=v)))).toList())),const SizedBox(height:16),
        Row(children:[Expanded(child:Text('Community feed',style:Theme.of(context).textTheme.titleLarge)),Text('${posts.length} stories',style:const TextStyle(color:Palette.muted,fontSize:11))]),const SizedBox(height:12),
        if(posts.isEmpty)const GlassCard(child:Text('No stories match these filters. Try resetting them.')),
        ...posts.map((p)=>Padding(padding:const EdgeInsets.only(bottom:12),child:_PostCard(post:p))),
        ActionButton(text:'Share your travel story',icon:Icons.edit_note_rounded,onTap:()=>_compose(context)),
      ],
      const SizedBox(height:12),const Text('DEMO COMMUNITY · Fictional profiles and posts. No real messages or contacts.',style:TextStyle(color:Palette.muted,fontSize:10)),
    ]);
  }
  void _compose(BuildContext context)=>showModalBottomSheet<void>(context:context,isScrollControlled:true,backgroundColor:Palette.surface,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(26))),builder:(_)=>const _PostComposer());
}

class _PostCard extends StatelessWidget {
  final TravelPost post;
  const _PostCard({required this.post});
  @override
  Widget build(BuildContext context){
    final store=RoamScope.of(context);
    final liked=store.likes.contains(post.id);
    return GlassCard(onTap:()=>_openStory(context,post),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        CircleAvatar(radius:19,backgroundColor:post.color.withOpacity(.20),child:Text(post.initials,style:TextStyle(color:post.color,fontWeight:FontWeight.w700,fontSize:11))),
        const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(post.name,style:const TextStyle(color:Palette.white,fontSize:12,fontWeight:FontWeight.w700)),const SizedBox(height:3),Text('${post.city} · ${post.when}',style:const TextStyle(color:Palette.muted,fontSize:10.5))])),
        const Icon(Icons.more_horiz_rounded,color:Palette.muted),
      ]),
      const SizedBox(height:10),
      Text('${post.age} yrs · ${post.category} · €${post.budget} · ${post.tripDate}',style:const TextStyle(color:Palette.muted,fontSize:10)),
      if(post.reviewRating>0) Text('${List.filled(post.reviewRating,'★').join()}${List.filled(5-post.reviewRating,'☆').join()}  ${post.reviewRating}/5',style:const TextStyle(color:Palette.orange)),
      const SizedBox(height:8),
      Text(post.title,style:const TextStyle(color:Palette.white,fontWeight:FontWeight.w700,fontSize:17,letterSpacing:-.3)),
      const SizedBox(height:7),
      Text(post.body,maxLines:3,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Palette.muted,height:1.5,fontSize:11.7)),
      const SizedBox(height:12),
      Row(children:[
        Pill(text:post.tag,color:Palette.purple,selected:true),
        const Spacer(),
        IconButton(onPressed:()=>store.toggleLike(post.id),icon:Icon(liked?Icons.favorite_rounded:Icons.favorite_border_rounded,color:liked?Palette.pink:Palette.muted,size:19),tooltip:'Helpful'),
        Text('${post.likes+(liked?1:0)}',style:const TextStyle(color:Palette.muted,fontSize:11)),
        const SizedBox(width:8),
        const Icon(Icons.chat_bubble_outline_rounded,color:Palette.muted,size:17),
        const SizedBox(width:6),
        const Text('Read',style:TextStyle(color:Palette.muted,fontSize:11)),
      ]),
    ]));
  }
}

void _openStory(BuildContext context,TravelPost post){
  showModalBottomSheet<void>(context:context,isScrollControlled:true,backgroundColor:Palette.surface,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(27))),builder:(ctx){
    final store=RoamScope.of(ctx);
    final liked=store.likes.contains(post.id);
    return FractionallySizedBox(heightFactor:.73,child:SafeArea(top:false,child:ListView(padding:const EdgeInsets.all(22),children:[
      const SizedBox(height:4),
      Pill(text:post.tag,color:Palette.purple,selected:true),
      const SizedBox(height:18),
      Text(post.title,style:Theme.of(ctx).textTheme.headlineMedium),
      const SizedBox(height:8),
      Text('${post.name} · ${post.city} · ${post.when}',style:const TextStyle(color:Palette.muted,fontSize:11)),
      const MiniDivider(),
      if(post.reviewRating>0)Text('Rating: ${post.reviewRating}/5',style:const TextStyle(color:Palette.orange)),
      Text(post.body,style:const TextStyle(color:Palette.white,fontSize:15,height:1.65)),
      const SizedBox(height:22),
      ActionButton(text:liked?'Marked helpful ✓':'Mark this story helpful',icon:liked?Icons.favorite_rounded:Icons.favorite_border_rounded,onTap:()=>store.toggleLike(post.id),filled:!liked),
      const SizedBox(height:23),
      const Text('COMMUNITY CONVERSATION',style:TextStyle(color:Palette.mint,fontWeight:FontWeight.w700,fontSize:10,letterSpacing:1.2)),
      const SizedBox(height:10),
      const GlassCard(color:Palette.raised,child:Row(children:[Icon(Icons.forum_outlined,color:Palette.purple),SizedBox(width:12),Expanded(child:Text('Comments and verified traveller discussions will be added in a future version.',style:TextStyle(color:Palette.muted,fontSize:12,height:1.45)))])),
    ])));
  });
}

class _PostComposer extends StatefulWidget {
  const _PostComposer();
  @override
  State<_PostComposer> createState()=>_PostComposerState();
}
class _PostComposerState extends State<_PostComposer>{
  String title='';
  String body='';
  String country='Greece';
  String city='Athens';
  String category='Culture Lovers';
  String budget='';
  String age='';
  DateTime date=DateTime.now();
  String tag='Travel story';
  int rating=5;
  @override
  Widget build(BuildContext context){
    final store=RoamScope.of(context);
    return Padding(padding:EdgeInsets.fromLTRB(19,20,19,math.max(20.0,MediaQuery.viewInsetsOf(context).bottom+16)),child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Text('Share a travel story',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:6),
      const Text('A clickable prototype: your post appears in this session only.',style:TextStyle(color:Palette.muted,fontSize:11)),
      const SizedBox(height:17),
      _input('Title',onChanged:(v)=>title=v),
      const SizedBox(height:10),
      choiceField('Country',country,ExtraData.countries,(v)=>setState((){country=v;city=ExtraData.cities(v).first;})),
      const SizedBox(height:10),choiceField('City (validated catalogue)',city,ExtraData.cities(country),(v)=>setState(()=>city=v)),
      const SizedBox(height:10),choiceField('Travel category',category,travelCategories,(v)=>setState(()=>category=v)),
      const SizedBox(height:10),TextField(keyboardType:TextInputType.number,onChanged:(v)=>budget=v,decoration:_inputStyle('Trip budget (€ per person)')),
      const SizedBox(height:10),TextField(keyboardType:TextInputType.number,onChanged:(v)=>age=v,decoration:_inputStyle('Age (18+)')),
      const SizedBox(height:8),OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:date,firstDate:DateTime(2020),lastDate:DateTime(2035,12,31));if(d!=null&&mounted)setState(()=>date=d);},icon:const Icon(Icons.calendar_today),label:Text('Trip date: ${shortDate(date)}')),
      const SizedBox(height:10),
      TextField(maxLines:4,onChanged:(v)=>body=v,style:const TextStyle(color:Palette.white),decoration:_inputStyle('What would you tell another traveller?')),
      const SizedBox(height:14),
      Wrap(spacing:8,runSpacing:8,children:['Travel story','Budget tips','Hidden gems','Itineraries','Destination review'].map((v)=>Pill(text:v,color:Palette.purple,selected:tag==v,onTap:()=>setState(()=>tag=v))).toList()),
      if(tag=='Destination review') Row(children:List.generate(5,(i)=>IconButton(onPressed:()=>setState(()=>rating=i+1),icon:Icon(i<rating?Icons.star_rounded:Icons.star_border_rounded,color:Palette.orange)))),
      const SizedBox(height:19),
      ActionButton(text:'Publish mock story',icon:Icons.send_rounded,onTap:(){
        if(title.trim().isEmpty||body.trim().isEmpty||!ExtraData.cities(country).contains(city)||(int.tryParse(age)??0)<18||(int.tryParse(budget)??0)<=0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a title, story, valid city, age (18+) and positive budget.')));return;}
        final post=TravelPost(id:'new_${DateTime.now().microsecondsSinceEpoch}',name:store.profileName,initials:'ME',city:'$city, $country',age:int.parse(age),budget:int.parse(budget),category:category,tripDate:shortDate(date),reviewRating:tag=='Destination review'?rating:0,title:title.trim(),body:body.trim(),tag:tag,when:'Just now',likes:0,color:Palette.mint);
        store.addPost(post);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Story added to your demo feed.')));
      }),
    ])));
  }
  Widget _input(String hint,{required ValueChanged<String> onChanged})=>TextField(onChanged:onChanged,style:const TextStyle(color:Palette.white),decoration:_inputStyle(hint));
  InputDecoration _inputStyle(String hint)=>InputDecoration(hintText:hint,hintStyle:const TextStyle(color:Palette.muted,fontSize:12),filled:true,fillColor:Palette.raised,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:Palette.outline)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:Palette.outline)));
}
