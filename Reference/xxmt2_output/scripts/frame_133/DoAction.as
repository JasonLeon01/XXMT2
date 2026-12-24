if(titleLoad)
{
   var amachar = new Array("weakdef","weakatk","mysta","mylv","myhp","myatk","mydef","maxcharge","charge","ki","myexp");
   var ainvent = new Array("slimesilver","bigslimesilver","slimegold","bigslimegold","ykey","bkey","rkey","money","wwater","swater");
   var aprin = new Array("myhp","mydef","effect");
   i = 0;
   while(i < amachar.length)
   {
      if(amachar[i] == "mysta")
      {
         var stat = title_svdata["sv_machar" + amachar[i]];
         if(stat == "n")
         {
            _root.machar[amachar[i]] = "正常";
         }
         else if(stat == "w")
         {
            _root.machar[amachar[i]] = "衰弱";
         }
         else if(stat == "p")
         {
            _root.machar[amachar[i]] = "中毒";
         }
      }
      else
      {
         _root.machar[amachar[i]] = title_svdata["sv_machar" + amachar[i]];
      }
      i++;
   }
   i = 0;
   while(i < aprin.length)
   {
      _root.prinstate[aprin[i]] = title_svdata["sv_prin" + aprin[i]];
      i++;
   }
   i = 0;
   while(i < ainvent.length)
   {
      _root.key[ainvent[i]] = title_svdata["sv_item" + ainvent[i]];
      i++;
   }
   titleLoad = false;
   title_svdata = "";
   machar.weakMe(0);
}
