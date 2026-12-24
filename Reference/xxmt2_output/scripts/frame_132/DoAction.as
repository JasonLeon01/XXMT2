if(titleLoad)
{
   var aroot = new Array("wtver","poisondmg","nachieve","bachieve","gachieve","savemetimes","savemetoken","deepestbonus","balleffect","kocount","regen_amount","itemlist","needmo2","maxtired","bonus","seedtimes","addseed","prinx","priny","inrank","criatk","cridef","currx","curry","keynum","mapevent","manevent","needmo1","playtime","canfly","wtower","wf","deepestm","deepestr","deepests","sweq","sheq");
   _root.token = title_svdata.sv_token;
   _root.gametype = title_svdata.sv_othergametype;
   i = 0;
   while(i < aroot.length)
   {
      _root[aroot[i]] = title_svdata["sv_other" + aroot[i]];
      i++;
   }
   i = 0;
   while(i < 5)
   {
      _root.sword[i] = title_svdata["sv_sword" + i];
      _root.shield[i] = title_svdata["sv_shield" + i];
      i++;
   }
   i = 1;
   while(i <= 25)
   {
      if(title_svdata["sv_m" + i] != undefined)
      {
         _root["m" + i] = title_svdata["sv_m" + i];
      }
      else
      {
         var version = 0;
         while(title_svdata["sv_m" + i + "_" + version] != undefined)
         {
            _root["m" + i + "_" + version] = title_svdata["sv_m" + i + "_" + version];
            version++;
         }
      }
      i++;
   }
   i = 1;
   while(i <= 25)
   {
      if(title_svdata["sv_r" + i] != undefined)
      {
         _root["r" + i] = title_svdata["sv_r" + i];
      }
      else
      {
         var version = 0;
         while(title_svdata["sv_r" + i + "_" + version] != undefined)
         {
            _root["r" + i + "_" + version] = title_svdata["sv_r" + i + "_" + version];
            version++;
         }
      }
      i++;
   }
   i = 1;
   while(i <= 10)
   {
      _root["s" + i] = title_svdata["sv_s" + i];
      i++;
   }
   i = 1;
   while(i <= 20)
   {
      _root["x" + i] = title_svdata["sv_x" + i];
      i++;
   }
   i = 1;
   while(i <= 3)
   {
      _root["o" + i] = title_svdata["sv_o" + i];
      i++;
   }
   i = 1;
   while(i <= 15)
   {
      _root["p" + i] = title_svdata["sv_p" + i];
      i++;
   }
}
if(wtower == "z")
{
   var rank = 0;
   if(_root.wf == 1)
   {
      _root.bonusEndHP = -1;
   }
   else
   {
      var hpdiff = _root.bonusStartHP - _root.bonusEndHP;
      if(hpdiff < 50 * _root.bonusMonsterCount)
      {
         rank = 4;
         if(_root.wf > 15)
         {
            _root.getAchievement("bachieve",0);
         }
      }
      else if(hpdiff < 200 * _root.bonusMonsterCount)
      {
         rank = 3;
      }
      else if(hpdiff < 400 * _root.bonusMonsterCount)
      {
         rank = 2;
      }
      else if(hpdiff < 600 * _root.bonusMonsterCount)
      {
         rank = 1;
      }
      else
      {
         rank = 0;
      }
   }
   _root.bonusStartHP = _root.machar.myhp;
   if(gametype == "normal")
   {
      var itemCount = 0;
      var monsterCount = 2 + Math.floor(_root.wf / 5);
      var i = 0;
      while(i < rank)
      {
         if(random(100) < 20)
         {
            itemCount++;
         }
         i++;
      }
      _root.bonusMonsterCount = monsterCount;
      var mypos = generateBonusMap(itemCount + monsterCount);
      var wallmode = random(5);
      formatBonusMap(monsterCount,itemCount,normalBonusMax);
      _root.currx = mypos.tx + 1;
      _root.curry = mypos.ty + 1;
      i = 0;
      while(i < 11)
      {
         j = 0;
         while(j < 11)
         {
            creategrid(convertGridcode(grid(j,i),wallmode),j + 1,i + 1);
            j++;
         }
         i++;
      }
   }
   else
   {
      if(_root.wf == 99)
      {
         recordGame(1);
         _root.gotoAndStop("submit_ranking");
      }
      var itemCount = 0;
      var monsterCount = 2 + Math.floor(_root.wf / 5);
      if(random(100) < 30)
      {
         itemCount++;
      }
      var i = 0;
      while(i < rank)
      {
         if(random(100) < 10)
         {
            itemCount++;
         }
         i++;
      }
      _root.bonusMonsterCount = monsterCount;
      _root.bonusItemCount = itemCount;
      var mypos = generateBonusMap(itemCount + monsterCount);
      var wallmode = random(5);
      formatBonusMap(monsterCount,itemCount,bonusMax);
      _root.currx = mypos.tx + 1;
      _root.curry = mypos.ty + 1;
      i = 0;
      while(i < 11)
      {
         j = 0;
         while(j < 11)
         {
            creategrid(convertGridcode(grid(j,i),wallmode),j + 1,i + 1);
            j++;
         }
         i++;
      }
   }
}
else
{
   var fr_key = wtower + wf;
   if(wtver != "")
   {
      fr_key += wtver;
   }
   var gen = _root[fr_key].split("$");
   i = 0;
   while(i < 11)
   {
      j = 0;
      while(j < 11)
      {
         creategrid(gen[i * 11 + j],j + 1,i + 1);
         j++;
      }
      i++;
   }
}
me._x = _root.map._x + (_root.currx - 1) * 32;
me._y = _root.map._y + (_root.curry - 1) * 32;
machar.weakMe(0);
if(_root.checkEvent("itemlist",2))
{
   movePrin();
   prinstate._visible = true;
}
else
{
   prin._x = 1000;
   prin._y = 1000;
   prinstate._visible = false;
}
triniti_state.updateUI();
