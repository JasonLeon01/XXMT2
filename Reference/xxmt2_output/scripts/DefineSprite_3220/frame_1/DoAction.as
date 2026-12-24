createObj = function()
{
   var _loc2_ = random(100);
   var _loc5_ = "sword_rubbish";
   var _loc3_ = 0;
   if(_loc2_ < 50)
   {
      _loc5_ = "sword_p" + whichpart;
      whichpart = ++whichpart % 5;
   }
   _loc2_ = random(100);
   if(_loc2_ < 20)
   {
      _loc3_ = 1;
   }
   else if(_loc2_ < 40)
   {
      _loc3_ = 2;
   }
   else if(_loc2_ < 60)
   {
      _loc3_ = 3;
   }
   else if(_loc2_ < 80)
   {
      _loc3_ = 4;
   }
   var _loc4_ = this.attachMovie(_loc5_,"o" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc4_._x = _loc3_ * 20 + 5;
   _loc4_._y = appeary;
   _loc4_.intrack = _loc3_;
   wait = random(20) + 15;
};
getMainPartX = function()
{
   return smain._x - this._x;
};
getMainPartLength = function()
{
   return smain.mylength;
};
getMainPartState = function()
{
   return smain.mystate;
};
getMainPartTrack = function()
{
   return smain.currentpos;
};
breakSword = function()
{
   smain.gotoAndPlay("break");
};
joinSword = function(nowState, newState, addLength, whichPart)
{
   var _loc3_;
   if(getMainPartState() == nowState)
   {
      this[whichPart].mystate = 1;
      this[whichPart]._y = -1 * getMainPartLength();
      _loc3_ = this.attachMovie("sword_effect","e" + this.getNextHighestDepth(),this.getNextHighestDepth());
      _loc3_._x = this[whichPart]._x;
      _loc3_._y = this[whichPart]._y;
      smain.mystate = newState;
      smain.mylength += addLength;
   }
   else
   {
      this[whichPart].gotoAndPlay("break");
      breakSword();
   }
};
updateSpd = function()
{
   spd = (_parent.maxhp - _root.battle.mtmphp) / _parent.maxhp * 8 + 4;
};
littleHitMe = function()
{
   var _loc3_ = _root.battle;
   var _loc4_ = 5;
   _root.showDmg(_loc4_,_loc3_.mypic._x - 16,_loc3_.mypic._y + 20);
   _loc3_.tmphp -= _loc4_;
   _parent.getbonus -= _loc4_;
   if(_loc3_.tmphp <= 0)
   {
      _loc3_.tmphp = 0;
      _parent.gotoAndPlay("dis");
   }
};
appeary = -200;
wait = 10;
whichpart = 0;
smain = _parent.sword_main;
spd = 0;
updateSpd();
