hitMon = function()
{
   var _loc3_ = 1 * (!_root.checkEvent("itemlist",5) ? 1 : _root.ratio);
   var _loc2_ = t.attachMovie("g17","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
   _loc2_._x = t.monpic._x;
   _loc2_._y = t.monpic._y;
   _root.showDmg(_loc3_,t.monpic._x - 16,t.monpic._y + 20);
   t.mtmphp -= _loc3_;
   if(t.mtmphp <= 0)
   {
      t.mtmphp = 0;
      gotoAndStop("dis");
      play();
   }
};
hitMe = function()
{
   var _loc2_ = t.attachMovie("g17","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
   _loc2_._x = t.mypic._x;
   _loc2_._y = t.mypic._y;
   _root.showDmg(damage,t.mypic._x - 16,t.mypic._y + 20);
   t.tmphp -= damage;
   getbonus -= damage;
   if(t.tmphp <= 0)
   {
      t.tmphp = 0;
      gotoAndStop("dis");
      play();
   }
};
defend = function(type)
{
   if(crashtype != 0)
   {
      if(type == crashtype)
      {
         gotoAndStop("success");
         play();
      }
      else
      {
         gotoAndStop("fail");
         play();
      }
   }
};
t = _root.battle;
maxhp = t.mtmphp;
crashtype = 0;
damage = _root.battle.grid.myatk;
getbonus = 750;
