if(wtower == "z")
{
   if(dir == "t")
   {
      var target_loc = _root.tele_point[wtower + "_" + wf + "_" + currx + "_" + curry];
      if(target_loc != undefined)
      {
         target_loc = target_loc.split("_");
         wtower = target_loc[0];
         wf = parseInt(target_loc[1]);
         currx = parseInt(target_loc[2]);
         curry = parseInt(target_loc[3]);
      }
   }
   else if(dir == "d")
   {
      wf += 1;
      if(wf > deepestbonus)
      {
         deepestbonus = wf;
      }
      if(wf % 5 == 0 && gametype != "normal")
      {
         wtower = "x";
         wf = 22;
         currx = 6;
         curry = 11;
         help_book = !help_book;
      }
      if(wf > normalBonusMax && gametype == "normal")
      {
         wtower = "x";
         wf = 23;
         currx = 6;
         curry = 11;
      }
      if(wf > bonusMax && gametype == "bonus")
      {
         wtower = "x";
         wf = 24;
         currx = 6;
         curry = 11;
      }
   }
   _root.bonusEndHP = _root.machar.myhp - _root.bonusItemCount * 100;
}
else
{
   var fr_key = wtower + wf;
   if(wtver != "")
   {
      fr_key += wtver;
   }
   _root[fr_key] = "";
   i = 1;
   while(i < 12)
   {
      j = 1;
      while(j < 12)
      {
         _root[fr_key] += _root.map["p" + j + "_" + i].maptype + "$";
         j++;
      }
      i++;
   }
   wtver = "";
   if(dir == "u")
   {
      wf = parseInt(wf) + 1;
   }
   else if(dir == "d")
   {
      wf -= 1;
   }
   else if(dir == "f")
   {
      wf = tmpwf;
      if(tmpver != -1)
      {
         wtver = "_" + tmpver;
      }
   }
   else if(dir == "t")
   {
      var target_loc = _root.tele_point[wtower + "_" + wf + "_" + currx + "_" + curry];
      if(target_loc != undefined)
      {
         target_loc = target_loc.split("_");
         wtower = target_loc[0];
         wf = parseInt(target_loc[1]);
         currx = parseInt(target_loc[2]);
         curry = parseInt(target_loc[3]);
         if(target_loc[4] != undefined)
         {
            wtver = "_" + target_loc[4];
         }
      }
   }
   else if(dir == "p")
   {
      wtower = "o";
      wf = tmpwf;
   }
   else if(dir == "v")
   {
      var target_floor = _root.floor_version[wtower + "_" + wf + "_" + currx + "_" + curry].split("_");
      wf = target_floor[0];
      wtver = "_" + target_floor[1];
      _root.debugTxt = wtower + "_" + wf;
      switch(target_floor[1])
      {
         case "0":
            if(wf == 6)
            {
               _root.enableEvent("mapevent",12);
            }
            else if(wf == 7)
            {
               _root.enableEvent("mapevent",14);
            }
            else if(wf == 8)
            {
               _root.enableEvent("mapevent",16);
            }
            else if(wf == 9)
            {
               _root.enableEvent("mapevent",18);
            }
            else if(wf == 21)
            {
               _root.enableEvent("mapevent",20);
            }
            else if(wf == 22)
            {
               _root.enableEvent("mapevent",22);
            }
            else if(wf == 23)
            {
               _root.enableEvent("mapevent",24);
            }
            break;
         case "1":
            if(wf == 6)
            {
               _root.enableEvent("mapevent",13);
            }
            else if(wf == 7)
            {
               _root.enableEvent("mapevent",15);
            }
            else if(wf == 8)
            {
               _root.enableEvent("mapevent",17);
            }
            else if(wf == 9)
            {
               _root.enableEvent("mapevent",19);
            }
            else if(wf == 21)
            {
               _root.enableEvent("mapevent",21);
            }
            else if(wf == 22)
            {
               _root.enableEvent("mapevent",23);
            }
            else if(wf == 23)
            {
               _root.enableEvent("mapevent",25);
            }
      }
   }
   if(wtower == "m")
   {
      if(wf > deepestm)
      {
         deepestm = wf;
      }
   }
   else if(wtower == "r")
   {
      if(wf < deepestr)
      {
         deepestr = wf;
      }
   }
   else if(wtower == "s")
   {
      if(wf > deepests)
      {
         deepests = wf;
      }
   }
   if(wtower == "p" && _root.playtime < 28800)
   {
      _root.getAchievement("nachieve",22);
   }
}
