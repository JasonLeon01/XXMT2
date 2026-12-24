onme = function()
{
   var _loc2_;
   var _loc3_;
   if(!_root.checkEvent("itemlist",4))
   {
      _loc2_ = _root.attachMovie("gfire","gfx" + _root.getNextHighestDepth(),_root.getNextHighestDepth());
      _loc2_._x = _root.me._x + 16;
      _loc2_._y = _root.me._y + 16;
      if(_root.machar.myhp <= 50)
      {
         _root.machar.myhp = 0;
         stopAllSounds();
         _root.diereason = "被熔岩烧死";
         _root.control = "died";
         _loc3_ = _root.attachMovie("wgameover","over",_root.getNextHighestDepth());
         _loc3_._x = 210;
         _loc3_._y = 170;
      }
      else
      {
         _root.machar.myhp -= 50;
      }
   }
   else
   {
      _loc2_ = _root.attachMovie("gice","gfx" + _root.getNextHighestDepth(),_root.getNextHighestDepth());
      _loc2_._x = _root.me._x + 16;
      _loc2_._y = _root.me._y + 16;
      if(_root.machar.myhp <= 10)
      {
         _root.machar.myhp = 0;
         stopAllSounds();
         _root.control = "died";
         _loc3_ = _root.attachMovie("wgameover","over",_root.getNextHighestDepth());
         _loc3_._x = 210;
         _loc3_._y = 170;
      }
      else
      {
         _root.machar.myhp -= 10;
      }
      _root.chgrid("f3",idx,idy);
   }
};
