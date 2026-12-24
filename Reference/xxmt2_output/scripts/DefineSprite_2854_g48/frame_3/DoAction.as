function takeDamage(dmg, who)
{
   var _loc2_ = _root.battle;
   var _loc3_;
   if(who == "me")
   {
      _loc2_.tmphp -= dmg;
   }
   else if(who == "prin")
   {
      if(_root.prinstate.effect == 1)
      {
         _loc3_ = _loc2_.attachMovie("gprin1","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.battleprin._x;
         _loc3_._y = _loc2_.battleprin._y;
         _loc2_.mtmphp -= Math.round(dmg / 2);
      }
      else if(_root.prinstate.effect == 2)
      {
         _loc3_ = _loc2_.attachMovie("gprin3","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.battleprin._x;
         _loc3_._y = _loc2_.battleprin._y;
         _loc2_.mtmptir += 5;
      }
      else if(_root.prinstate.effect == 3)
      {
         _loc3_ = _loc2_.attachMovie("gprin2","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.battleprin._x;
         _loc3_._y = _loc2_.battleprin._y;
         _root.addKi(_loc2_,Math.round(dmg / 3));
      }
      _loc2_.battleprin.ptmphp -= dmg;
   }
   checkDie();
}
function checkDie()
{
   var _loc2_ = _root.battle;
   if(_loc2_.tmphp <= 0)
   {
      _loc2_.tmphp = 0;
      _loc2_.gotoAndPlay("die");
      gotoAndStop("end");
      play();
   }
   else if(_root.checkEvent("itemlist",2) && _loc2_.battleprin.ptmphp <= 0)
   {
      _loc2_.battleprin.ptmphp = 0;
      _loc2_.gotoAndPlay("die");
      gotoAndStop("end");
      play();
   }
   else if(_loc2_.mtmphp <= 0)
   {
      _loc2_.mtmphp = 0;
      _loc2_.gotoAndPlay("win");
      gotoAndStop("end");
      play();
   }
}
ratio = 0.8;
