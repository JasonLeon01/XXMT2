randString = function()
{
   var _loc4_ = "";
   var _loc5_ = random(7) + 7;
   var _loc3_ = 0;
   var _loc2_;
   var _loc1_;
   while(_loc3_ < _loc5_)
   {
      _loc2_ = random(90);
      _loc1_ = "";
      if(_loc2_ < 30)
      {
         _loc1_ = "1";
      }
      else if(_loc2_ < 60)
      {
         _loc1_ = "2";
      }
      else
      {
         _loc1_ = "3";
      }
      _loc4_ += _loc1_;
      _loc3_ = _loc3_ + 1;
   }
   return _loc4_;
};
getAllowTime = function()
{
   var _loc2_ = Math.floor(_parent.mtmphp / maxhp * 600);
   return _loc2_ >= 100 ? _loc2_ : 100;
};
commandInput = function(v)
{
   if(commands.charAt(0) == v)
   {
      commands = commands.slice(1);
      pool.updatePool();
      if(commands.length == 0)
      {
         gotoAndStop("reload");
         play();
      }
   }
   else
   {
      hitMe();
   }
};
hitMe = function()
{
   var _loc2_ = t.attachMovie("g16","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
   _loc2_._x = t.mypic._x;
   _loc2_._y = t.mypic._y;
   _root.showDmg(damage,t.mypic._x - 16,t.mypic._y + 20);
   hit.gotoAndPlay("hit");
   t.tmphp -= damage;
   getbonus -= damage;
   if(t.tmphp <= 0)
   {
      t.tmphp = 0;
      gotoAndStop("finish");
      play();
   }
};
maxhp = _parent.mtmphp;
time = 0;
commands = "";
t = _root.battle;
damage = _root.battle.grid.myatk;
getbonus = 1000;
