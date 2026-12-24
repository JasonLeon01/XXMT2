myballs = new Array();
monballs = new Array();
t = _root.battle;
maxhp = t.mtmphp;
damage = _root.battle.grid.myatk;
getbonus = 2000;
hitMon = function()
{
   var _loc3_ = 1;
   var _loc2_ = t.attachMovie("g46","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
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
   var _loc3_ = this.attachMovie("gfire","gfx" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc3_._x = char._x;
   _loc3_._y = char._y;
   _root.showDmg(damage,t.mypic._x - 16,t.mypic._y + 20);
   hit.gotoAndPlay("hit");
   t.tmphp -= damage;
   getbonus -= damage;
   if(t.tmphp <= 0)
   {
      t.tmphp = 0;
      gotoAndStop("dis");
      play();
   }
};
checkHit = function(balltype)
{
   if(shield.can_hit && balltype != shield.defend && balltype != "magic")
   {
      hitMon();
      shield.reset();
   }
   else
   {
      hitMe();
   }
};
addMyBall = function(ball)
{
   myballs.push(ball);
};
addMonBall = function(ball)
{
   monballs.push(ball);
};
addCoolDown = function()
{
   hit.gotoAndPlay("cd");
   monster.cooldown += 20 + Math.round(30 * t.mtmphp / maxhp);
};
removeMyBall = function(ball)
{
   var _loc1_ = 0;
   while(_loc1_ < myballs.length)
   {
      if(myballs[_loc1_] === ball)
      {
         myballs.splice(_loc1_,1);
         return true;
      }
      _loc1_ = _loc1_ + 1;
   }
};
removeMonBall = function(ball)
{
   var _loc1_ = 0;
   while(_loc1_ < monballs.length)
   {
      if(monballs[_loc1_] === ball)
      {
         monballs.splice(_loc1_,1);
         return true;
      }
      _loc1_ = _loc1_ + 1;
   }
};
getMyFirstBall = function()
{
   var _loc4_ = new Object();
   if(myballs.length == 0)
   {
      _loc4_.which = char;
      _loc4_.px = char._x - 10;
      return _loc4_;
   }
   var _loc2_ = char._x;
   var _loc3_ = 0;
   var _loc5_ = 0;
   var _loc1_ = 0;
   while(_loc1_ < myballs.length)
   {
      if(myballs[_loc1_]._x < _loc2_)
      {
         _loc2_ = myballs[_loc1_]._x;
         _loc3_ = myballs[_loc1_];
         _loc5_ = _loc1_;
      }
      _loc1_ = _loc1_ + 1;
   }
   _loc4_.which = _loc3_;
   _loc4_.px = _loc2_;
   return _loc4_;
};
getMonFirstBall = function()
{
   var _loc4_ = new Object();
   if(monballs.length == 0)
   {
      _loc4_.which = monster;
      _loc4_.px = monster._x + 10;
      return _loc4_;
   }
   var _loc2_ = monster._x;
   var _loc3_ = 0;
   var _loc5_ = 0;
   var _loc1_ = 0;
   while(_loc1_ < monballs.length)
   {
      if(monballs[_loc1_]._x > _loc2_)
      {
         _loc2_ = monballs[_loc1_]._x;
         _loc3_ = monballs[_loc1_];
         _loc5_ = _loc1_;
      }
      _loc1_ = _loc1_ + 1;
   }
   _loc4_.which = _loc3_;
   _loc4_.px = _loc2_;
   return _loc4_;
};
myFireball = function()
{
   var _loc2_ = this.attachMovie("special7myfireball","ball" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc2_._x = char._x - 15;
   _loc2_._y = char._y + 23;
};
myIceball = function()
{
   var _loc2_ = this.attachMovie("special7myiceball","ball" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc2_._x = char._x - 25;
   _loc2_._y = char._y;
};
myMagicball = function()
{
   var _loc2_ = this.attachMovie("special7mymagicball","ball" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc2_._x = char._x - 50;
   _loc2_._y = char._y;
};
monball = function(theball)
{
   var _loc2_ = this.attachMovie("special7mon" + theball,"ball" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc2_._x = monster._x + 13;
   _loc2_._y = monster._y;
};
getMyBallSpeed = function()
{
   return 13;
};
getMonBallSpeed = function()
{
   return 5 + random(5);
};
