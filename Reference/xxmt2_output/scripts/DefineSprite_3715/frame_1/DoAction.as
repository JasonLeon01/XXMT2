function calDamage()
{
   var _loc2_ = _root.machar;
   if(_loc2_.myatk - _loc2_.weakatk <= mdf)
   {
      if(mdf - (_loc2_.myatk - _loc2_.weakatk) > _root.criatk)
      {
         return "DIE";
      }
      eachDamage = 1;
   }
   else
   {
      eachDamage = _loc2_.myatk - _loc2_.weakatk - mdf;
   }
   turn = mhp / eachDamage;
   turn = Math.ceil(turn) - 1;
   if(mspec.indexOf("魔法") != -1 || mspec.indexOf("秘术") != -1)
   {
      eachDamage = mat;
   }
   else
   {
      if(mat <= _loc2_.mydef - _loc2_.weakdef)
      {
         if(_loc2_.mydef - _loc2_.weakdef - mat > _root.cridef)
         {
            return 0;
         }
         eachDamage = 1;
      }
      else
      {
         eachDamage = mat - (_loc2_.mydef - _loc2_.weakdef);
      }
      if(mspec == "狂战士之斧")
      {
         eachDamage += 100;
      }
   }
   return eachDamage * mtime * turn;
}
showData = function(index)
{
   me1 = _root.monsdetail[index];
   pic.attachMovie(me1.maptype,"monpic",100);
   mhp = me1.myhp;
   mat = me1.myatk;
   if(me1.special == "暗魔法" && mat >= _root.machar.mydef)
   {
      mat = me1.myatk * 3;
   }
   mdf = me1.mydef;
   mchar = me1.maxcharge;
   mname = me1.myname;
   mgold = me1.mygold;
   mexp = me1.myexp;
   mtime = me1.mytimes;
   if(me1.special == undefined)
   {
      mspec = "没有";
   }
   else
   {
      mspec = me1.special;
   }
   mdama = calDamage();
};
stop();
