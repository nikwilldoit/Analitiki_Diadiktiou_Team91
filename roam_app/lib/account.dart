part of 'main.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onFinish;
  final bool startWithAuth;
  const WelcomeScreen({super.key,required this.onFinish,this.startWithAuth=false});
  @override State<WelcomeScreen> createState()=>_WelcomeScreenState();
}
class _WelcomeScreenState extends State<WelcomeScreen> {
  int step=0;
  late bool auth;
  @override void initState(){super.initState();auth=widget.startWithAuth;}
  bool signUp=true;
  final name=TextEditingController(), email=TextEditingController(), password=TextEditingController();
  String error='';
  @override void dispose(){name.dispose();email.dispose();password.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final store=RoamScope.of(context);
    const icons=[Icons.public_rounded,Icons.favorite_border_rounded,Icons.auto_awesome_rounded,Icons.groups_rounded];
    const titles=['Your world, in colour.','Collect your travel dreams.','A trip that feels like you.','Explore together.'];
    const descriptions=['Mark countries you visited, wish to see or have planned. Your passport grows with every journey.','Browse destinations, local experiences and travel ideas. Save the places that inspire you.','ROAM combines your travel history, interests and trip preferences into personalised recommendations.','Read traveller stories, find compatible travel buddies and ask the ROAM Copilot for inspiration.'];
    return Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[const Icon(Icons.travel_explore_rounded,color:Palette.mint),const SizedBox(width:10),const Text('ROAM',style:TextStyle(letterSpacing:2,fontWeight:FontWeight.w700,fontSize:21)),const Spacer(),TextButton(onPressed:widget.onFinish,child:const Text('Skip / Guest'))]),
      const SizedBox(height:35),
      if(!auth)...[
        Container(height:210,decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(colors:[Color(0xFF214747),Color(0xFF202C46)])),child:Center(child:Icon(icons[step],size:115,color:step==1?Palette.purple:step==2?Palette.orange:Palette.mint))),
        const SizedBox(height:28),Text(titles[step],style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:12),Text(descriptions[step],style:const TextStyle(color:Palette.muted,fontSize:16,height:1.55)),const SizedBox(height:25),
        Row(children:List.generate(4,(i)=>Expanded(child:Container(height:4,margin:const EdgeInsets.only(right:5),decoration:BoxDecoration(borderRadius:BorderRadius.circular(9),color:i==step?Palette.mint:Palette.outline))))),const SizedBox(height:24),
        ActionButton(text:step==3?'Get started':'Continue',icon:Icons.arrow_forward_rounded,onTap:()=>setState((){if(step==3){auth=true;}else{step++;}})),
        TextButton(onPressed:()=>setState((){auth=true;signUp=false;}),child:const Text('Already have an account?')),
        if(step>0) TextButton(onPressed:()=>setState(()=>step--),child:const Text('Back')),
      ]else...[
        Text(signUp?'Create your travel profile':'Welcome back',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),const Text('Demo account · stored only in this session. Use sample credentials.',style:TextStyle(color:Palette.muted)),const SizedBox(height:18),
        if(signUp)...[TextField(controller:name,decoration:fieldDecoration('Name')),const SizedBox(height:10)],
        TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:fieldDecoration('Email')),const SizedBox(height:10),TextField(controller:password,obscureText:true,decoration:fieldDecoration('Demo password (6+ characters)')),const SizedBox(height:12),
        if(error.isNotEmpty) Text(error,style:const TextStyle(color:Palette.orange)),const SizedBox(height:10),
        ActionButton(text:signUp?'Sign up':'Log in',icon:Icons.login_rounded,onTap:(){if(!email.text.contains('@')||!email.text.contains('.')||password.text.length<6||(signUp&&name.text.trim().isEmpty)){setState(()=>error='Enter a name (sign up), valid email and 6+ characters.');return;}store.saveProfile(signUp?name.text:email.text.split('@').first,email.text,store.origin,store.avatar,store.photoUrl,true);widget.onFinish();}),
        const SizedBox(height:10),ActionButton(text:'Continue as guest',icon:Icons.person_outline,filled:false,onTap:widget.onFinish),TextButton(onPressed:()=>setState((){signUp=!signUp;error='';}),child:Text(signUp?'Log in instead':'Create an account')),
      ],
    ]))))));
  }
}
InputDecoration fieldDecoration(String label)=>InputDecoration(labelText:label,filled:true,fillColor:Palette.raised,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Palette.outline)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Palette.outline)));
Widget choiceField(String label,String current,List<String> items,ValueChanged<String> change)=>DropdownButtonFormField<String>(key:ValueKey('$label:$current'),isExpanded:true,value:items.contains(current)?current:null,decoration:fieldDecoration(label),dropdownColor:Palette.raised,items:items.map((e)=>DropdownMenuItem(value:e,child:Text(e,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)change(v);});
class ProfileAvatar extends StatelessWidget {
  final String avatar,url;
  const ProfileAvatar({super.key,required this.avatar,required this.url});
  @override Widget build(BuildContext context)=>CircleAvatar(radius:33,backgroundColor:Palette.raised,child:ClipOval(child:url.isEmpty?Text(avatar,style:const TextStyle(fontSize:29)):Image.network(url,width:66,height:66,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Text(avatar,style:const TextStyle(fontSize:29)))));
}
class ProfileScreen extends StatelessWidget {
  final VoidCallback onAccount;
  const ProfileScreen({super.key,required this.onAccount});
  @override Widget build(BuildContext context){final store=RoamScope.of(context);return PageFrame(children:[
    const SectionHeading(label:'MY ROAM',title:'Your travel profile',subtitle:'Your identity, interests and saved trip plans.'),const SizedBox(height:18),
    GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[ProfileAvatar(avatar:store.avatar,url:store.photoUrl),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(store.profileName,style:Theme.of(context).textTheme.titleLarge),Text(store.signedIn?store.email:'Guest mode',style:const TextStyle(color:Palette.muted)),Text(store.origin,style:const TextStyle(color:Palette.mint))]))]),const SizedBox(height:14),ActionButton(text:'Edit profile',icon:Icons.edit_outlined,onTap:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,backgroundColor:Palette.surface,builder:(_)=>const _ProfileEditor())),const SizedBox(height:9),ActionButton(text:store.signedIn?'Sign out':'Sign up / Log in',icon:Icons.person_outline,filled:false,onTap:store.signedIn?store.signOut:onAccount)])),
    const SizedBox(height:20),const SectionHeading(label:'TRAVEL PREFERENCES',title:'What kind of traveller are you?'),const SizedBox(height:12),GlassCard(child:Wrap(spacing:8,runSpacing:8,children:travelCategories.map((v)=>Pill(text:v,selected:store.travelCategories.contains(v),onTap:()=>store.toggleCategory(v),color:Palette.purple)).toList())),
    const SizedBox(height:20),_TravelDnaCard(store:store),const SizedBox(height:20),Row(children:[Expanded(child:Text('Saved trips',style:Theme.of(context).textTheme.titleLarge)),Text('${store.savedTrips.length}',style:const TextStyle(color:Palette.mint))]),const SizedBox(height:12),
    if(store.savedTrips.isEmpty) const GlassCard(child:Text('Save a personalised trip from Plan trip to see it here.',style:TextStyle(color:Palette.muted))),
    ...store.savedTrips.values.map((t)=>Padding(padding:const EdgeInsets.only(bottom:10),child:GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${t.place.flag} ${t.place.city}, ${t.place.country}',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:5),Text('${t.days} days · €${t.cost} / person · ${t.companions}',style:const TextStyle(color:Palette.mint)),Text('${t.accommodation} · ${t.hotel} · ${t.transport} · ${t.localTransport} · ${t.season}',style:const TextStyle(color:Palette.muted)),if(t.dates!=null)Text('${shortDate(t.dates!.start)} – ${shortDate(t.dates!.end)}',style:const TextStyle(color:Palette.muted)),if(t.activities.isNotEmpty) Text(t.activities.join(' · '),style:const TextStyle(color:Palette.muted)),const SizedBox(height:8),Wrap(spacing:8,children:[Pill(text:'Find a buddy',icon:Icons.groups_outlined,onTap:()=>store.findBuddy(t.place.city,dates:t.dates)),Pill(text:'Remove',icon:Icons.delete_outline,onTap:(){store.removeSavedTrip(t.place.id);})])])))),
    const SizedBox(height:14),const Text('PROTOTYPE · No real accounts, uploads or bookings. Changes reset on restart.',style:TextStyle(color:Palette.muted,fontSize:10)),
  ]);}
}
class _ProfileEditor extends StatefulWidget {const _ProfileEditor();@override State<_ProfileEditor> createState()=>_ProfileEditorState();}
class _ProfileEditorState extends State<_ProfileEditor>{
  late TextEditingController name,mail,url;late String country,avatar;bool ready=false;
  @override void didChangeDependencies(){super.didChangeDependencies();if(!ready){final s=RoamScope.of(context);name=TextEditingController(text:s.profileName);mail=TextEditingController(text:s.email);url=TextEditingController(text:s.photoUrl);country=s.origin;avatar=s.avatar;ready=true;}}
  @override void dispose(){name.dispose();mail.dispose();url.dispose();super.dispose();}
  @override Widget build(BuildContext context){final s=RoamScope.of(context);final countries=GeoWorld.countries.map((c)=>c.name).toSet().toList()..sort();if(!countries.contains(country))countries.add(country);return SafeArea(child:SingleChildScrollView(padding:EdgeInsets.fromLTRB(20,20,20,20+MediaQuery.viewInsetsOf(context).bottom),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text('Edit profile',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:15),ProfileAvatar(avatar:avatar,url:url.text),const SizedBox(height:10),Wrap(spacing:6,children:['🌍','🏔️','🌊','🧭','🌇','🌴'].map((a)=>Pill(text:a,selected:a==avatar,onTap:()=>setState(()=>avatar=a))).toList()),const SizedBox(height:12),TextField(controller:url,onChanged:(_)=>setState((){}),decoration:fieldDecoration('Photo URL (optional HTTPS)')),const SizedBox(height:10),TextField(controller:name,decoration:fieldDecoration('Name')),const SizedBox(height:10),TextField(controller:mail,decoration:fieldDecoration('Email')),const SizedBox(height:10),choiceField('Country of origin',country,countries,(v)=>setState(()=>country=v)),const SizedBox(height:15),ActionButton(text:'Save profile',icon:Icons.check_rounded,onTap:(){if(url.text.trim().isNotEmpty&&!(Uri.tryParse(url.text.trim())?.scheme=='https')){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Use an HTTPS image URL or leave empty.')));return;}if(mail.text.isNotEmpty&&!mail.text.contains('@')){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a valid email.')));return;}s.saveProfile(name.text,mail.text,country,avatar,url.text,s.signedIn);Navigator.pop(context);})])));}
}
