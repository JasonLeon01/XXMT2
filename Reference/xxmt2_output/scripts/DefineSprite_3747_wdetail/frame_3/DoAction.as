function calDetail()
{
   var _loc3_ = _root.machar;
   var _loc4_ = _root.monsdetail[firstdata];
   monhp = _loc4_.myhp;
   montimes = _loc4_.mytimes;
   monmax = _loc4_.maxcharge;
   addkimyself = Math.round((_loc3_.mydef - _loc3_.weakdef) / _loc4_.myatk * 10);
   if(_loc3_.myatk - _loc3_.weakatk <= _loc4_.mydef)
   {
      if(_loc4_.mydef - (_loc3_.myatk - _loc3_.weakatk) > _root.criatk)
      {
         gvdmg = 0;
         eatdmg = "--";
         moncritical = "--";
         return "DIE";
      }
      gvdmg = 1;
   }
   else
   {
      gvdmg = _loc3_.myatk - _loc3_.weakatk - _loc4_.mydef;
   }
   helpmeaddki = Math.round(gvdmg / 3);
   turn = monhp / gvdmg;
   turn = Math.ceil(turn) - 1;
   moncritical = 0;
   var _loc2_ = 0;
   i = 0;
   while(i < turn * 2)
   {
      if(_loc2_ >= monmax && i % 2 == 1)
      {
         moncritical++;
         _loc2_ = 0;
      }
      else if(i % 2 == 0)
      {
         _loc2_ += helpmeaddki;
      }
      else
      {
         j = 0;
         while(j < montimes)
         {
            _loc2_ += addkimyself;
            j++;
         }
      }
      i++;
   }
   if(mspec.indexOf("魔法") != -1 || mspec.indexOf("秘术") != -1)
   {
      if(mspec == "暗魔法" && _loc4_.myatk >= _loc3_.mydef - _loc3_.weakdef)
      {
         eatdmg = _loc4_.myatk * 3;
      }
      else
      {
         eatdmg = _loc4_.myatk;
      }
   }
   else
   {
      if(_loc4_.myatk <= _loc3_.mydef - _loc3_.weakdef)
      {
         if(_loc3_.mydef - _loc3_.weakdef - _loc4_.myatk > _root.cridef)
         {
            eatdmg = 0;
            return 0;
         }
         eatdmg = 1;
      }
      else
      {
         eatdmg = _loc4_.myatk - (_loc3_.mydef - _loc3_.weakdef);
      }
      if(mspec == "狂战士之斧")
      {
         eatdmg += 100;
      }
   }
   return eatdmg * montimes * turn;
}
showMon = function()
{
   if(firstdata == 0)
   {
      prevp._alpha = 50;
   }
   else
   {
      prevp._alpha = 100;
   }
   if(firstdata >= _root.monsdetail.length - 1)
   {
      nextp._alpha = 50;
   }
   else
   {
      nextp._alpha = 100;
   }
   me = _root.monsdetail[firstdata];
   if(me == undefined)
   {
      mname = "--";
      mspec = "--";
      meffect = "--";
      monhp = "--";
      montimes = "--";
      monmax = "--";
      eatdmg = "--";
      gvdmg = "--";
      dmgresult = "--";
      monmax = "--";
      helpmeaddki = "--";
      addkimyself = "--";
      moncritical = "--";
      turn = "--";
   }
   else
   {
      pic.attachMovie(me.maptype,"monpic",100);
      mname = me.myname;
      mspec = me.special;
      meffect = me.effect;
      if(mspec == undefined)
      {
         mspec = "没有";
         meffect = "--";
      }
      dmgresult = calDetail();
   }
};
findNext = function()
{
   if(firstdata < _root.monsdetail.length - 1)
   {
      firstdata++;
      _root.sfx.gotoAndPlay("option");
      showMon();
   }
};
findPrev = function()
{
   if(firstdata > 0)
   {
      firstdata--;
      _root.sfx.gotoAndPlay("option");
      showMon();
   }
};
firstdata = 0;
showMon();
stop();
