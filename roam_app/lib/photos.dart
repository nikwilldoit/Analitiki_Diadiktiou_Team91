part of 'main.dart';

class DestinationPhoto {
  final String url,credit,license,source,licenseUrl;
  const DestinationPhoto(this.url,this.credit,this.license,this.source,this.licenseUrl);
}
class DestinationPhotos {
  static final _cache=<String,Future<DestinationPhoto?>>{};
  static Future<DestinationPhoto?> get(Destination p)=>_cache.putIfAbsent(p.id,()=>_fetch(p));
  static String _title(Destination p)=>switch(p.id){
    'us'=>'New York City','ma'=>'Marrakesh','ca-montreal'=>'Montreal','th-phuket'=>'Phuket (city)','id'=>'Denpasar','ch-zurich'=>'Zurich','deu-munich'=>'Munich','bra-rio'=>'Rio de Janeiro',_=>p.city,
  };
  static String _plain(dynamic value)=> (value?.toString()??'').replaceAll(RegExp(r'<[^>]*>'),'').replaceAll('&amp;','&').replaceAll('&quot;','"').replaceAll('&#39;',"'").replaceAll('&nbsp;',' ').trim();
  static Future<DestinationPhoto?> _fetch(Destination p) async {
    try {
      final pageUri=Uri.https('en.wikipedia.org','/w/api.php',{'action':'query','format':'json','formatversion':'2','origin':'*','prop':'pageimages','piprop':'thumbnail|name','pithumbsize':'800','pilicense':'free','redirects':'1','titles':_title(p)});
      final page=jsonDecode(await photoNet.fetchText(pageUri))['query']['pages'][0];
      final name=page['pageimage'] as String?;
      final thumbnail=page['thumbnail']?['source'] as String?;
      if(name==null||thumbnail==null||!thumbnail.startsWith('https://upload.wikimedia.org/')||!thumbnail.contains('/commons/'))return null;
      final metaUri=Uri.https('commons.wikimedia.org','/w/api.php',{'action':'query','format':'json','formatversion':'2','origin':'*','prop':'imageinfo','iiprop':'url|extmetadata','iiextmetadatafilter':'Artist|LicenseShortName|LicenseUrl|AttributionRequired','titles':'File:$name'});
      final data=jsonDecode(await photoNet.fetchText(metaUri))['query']['pages'][0]['imageinfo'][0];
      final meta=data['extmetadata'];
      final credit=_plain(meta?['Artist']?['value']);final license=_plain(meta?['LicenseShortName']?['value']);
      final source=data['descriptionurl'] as String?;
      if(credit.isEmpty||license.isEmpty||source==null)return null;
      return DestinationPhoto(thumbnail,credit,license,source,_plain(meta?['LicenseUrl']?['value']));
    } catch (_) {return null;}
  }
}
class RemotePhotoLayer extends StatelessWidget {
  final Destination place;
  const RemotePhotoLayer({super.key,required this.place});
  @override
  Widget build(BuildContext context) => FutureBuilder<DestinationPhoto?>(
    future: DestinationPhotos.get(place),
    builder: (context,snapshot) {
      final photo=snapshot.data;
      if(photo==null) return const Align(
        alignment:Alignment.bottomRight,
        child:Padding(padding:EdgeInsets.all(6),child:Text('Illustration',style:TextStyle(color:Colors.white70,fontSize:8))),
      );
      return Stack(fit:StackFit.expand,children:[
        IgnorePointer(child:Image.network(photo.url,fit:BoxFit.cover,
          webHtmlElementStrategy:WebHtmlElementStrategy.fallback,
          errorBuilder:(_,__,___)=>const Center(child:Text('Illustration · photo unavailable',style:TextStyle(color:Palette.white,fontSize:10))))),
        Positioned(right:5,bottom:5,child:Material(
          color:const Color(0xB0000000),borderRadius:BorderRadius.circular(9),
          child:InkWell(
            borderRadius:BorderRadius.circular(9),
            onTap:()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
              title:const Text('Photo credit'),
              content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(photo.credit),const SizedBox(height:8),Text(photo.license),if(photo.licenseUrl.isNotEmpty)SelectableText(photo.licenseUrl),const SizedBox(height:8),SelectableText(photo.source),
                const SizedBox(height:8),const Text('Source: Wikimedia Commons. Displayed with a crop.'),
              ])),
              actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close'))],
            )),
            child:const Padding(padding:EdgeInsets.symmetric(horizontal:6,vertical:3),child:Text('© / CC',style:TextStyle(color:Colors.white,fontSize:9))),
          ),
        )),
      ]);
    },
  );
}
