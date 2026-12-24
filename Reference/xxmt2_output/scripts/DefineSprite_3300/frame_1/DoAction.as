t = _root.battle;
maxhp = t.mtmphp;
damage = _root.battle.grid.myatk;
chartrack = 2;
offset = 3;
active_shield = -1;
hitMon = function()
{
   var _loc4_ = 1;
   var _loc3_ = t.attachMovie("g46","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
   _loc3_._x = t.monpic._x;
   _loc3_._y = t.monpic._y;
   _root.showDmg(_loc4_,t.monpic._x - 16,t.monpic._y + 20);
   t.mtmphp -= _loc4_;
   if(t.mtmphp <= 0)
   {
      t.mtmphp = 0;
      _parent.gotoAndPlay("dis");
   }
};
hitMe = function()
{
   var _loc4_ = this.attachMovie("gfire","gfx" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc4_._x = char._x;
   _loc4_._y = char._y;
   _root.showDmg(damage,t.mypic._x - 16,t.mypic._y + 20);
   fire_hit.gotoAndPlay("hit");
   t.tmphp -= damage;
   _parent.getbonus -= damage;
   if(t.tmphp <= 0)
   {
      t.tmphp = 0;
      _parent.gotoAndPlay("dis");
   }
};
moveLeft = function()
{
   if(chartrack > 1)
   {
      char._x -= 50;
      chartrack--;
      cancelShield();
      char.gotoAndPlay("left");
   }
};
moveRight = function()
{
   if(chartrack < 3)
   {
      char._x += 50;
      chartrack++;
      cancelShield();
      char.gotoAndPlay("right");
   }
};
shield = function()
{
   if(active_shield == -1)
   {
      active_shield = this.attachMovie("special6shield","gfx" + this.getNextHighestDepth(),this.getNextHighestDepth());
      active_shield._x = char._x;
      active_shield._y = char._y;
   }
};
cancelShield = function()
{
   if(active_shield != -1)
   {
      active_shield.active = false;
      active_shield = -1;
   }
};
createSomething = function()
{
   var _loc6_ = 2;
   var _loc4_ = 2;
   var _loc3_;
   var _loc5_;
   var _loc2_;
   var _loc1_;
   if(random(100) < 30)
   {
      trackno = 0;
      _loc3_ = track.attachMovie("special6beam","thing" + track.getNextHighestDepth(),track.getNextHighestDepth());
      _loc3_._x = offset;
      _loc3_._y = -50;
      _loc3_.active = true;
      _loc3_.trackno = 1;
   }
   else
   {
      _loc5_ = random(3) + 1;
      _loc2_ = new Array(-1,-1,-1);
      _loc1_ = 0;
      while(_loc1_ < _loc5_)
      {
         var trackno;
         do
         {
            trackno = random(3);
         }
         while(_loc2_[trackno] != -1);
         if(random(100) < 20 && _loc4_ > 0)
         {
            _loc2_[trackno] = getPotion();
            _loc4_ = _loc4_ - 1;
         }
         else if(_loc6_ > 0)
         {
            _loc2_[trackno] = "special6stone";
            _loc6_ = _loc6_ - 1;
         }
         _loc1_ = _loc1_ + 1;
      }
      _loc1_ = 0;
      while(_loc1_ < _loc5_)
      {
         if(_loc2_[_loc1_] != -1)
         {
            _loc3_ = track.attachMovie(_loc2_[_loc1_],"thing" + track.getNextHighestDepth(),track.getNextHighestDepth());
            _loc3_._x = offset + _loc1_ * 50;
            _loc3_._y = -50;
            _loc3_.active = true;
            _loc3_.trackno = _loc1_ + 1;
         }
         _loc1_ = _loc1_ + 1;
      }
   }
};
getPotion = function()
{
   var _loc1_ = "special6potion1";
   if(random(100) < 10)
   {
      _loc1_ = "special6potion3";
   }
   else if(random(100) < 40)
   {
      _loc1_ = "special6potion2";
   }
   return _loc1_;
};
healMe = function(amount)
{
   t.tmphp += amount;
   var _loc2_ = this.attachMovie("special6healtext","gfx" + this.getNextHighestDepth(),this.getNextHighestDepth());
   _loc2_.amount = amount;
   _loc2_._x = char._x;
   _loc2_._y = char._y - 20;
};
getSpeed = function()
{
   return 5 + timer.getAddSpeed();
};
