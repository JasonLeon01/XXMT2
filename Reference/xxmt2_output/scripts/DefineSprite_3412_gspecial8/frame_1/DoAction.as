current_slot = 0;
gem_slots = new Array(3);
gemTable = new Array("210","102","003","030","111","021","300");
t = _root.battle;
maxhp = t.mtmphp;
damage = _root.battle.grid.myatk;
getbonus = 3000;
hitMon = function()
{
   var _loc3_ = 1;
   var _loc2_ = t.attachMovie("g47","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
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
   var _loc2_ = t.attachMovie("g47","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
   _loc2_._x = t.mypic._x;
   _loc2_._y = t.mypic._y;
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
getCounter = function()
{
   return 5 + Math.round(20 * t.mtmphp / maxhp);
};
insertSlot = function(gem)
{
   var _loc2_;
   if(current_slot != 3)
   {
      _loc2_ = "";
      gem_slots[current_slot] = gem;
      switch(gem)
      {
         case 1:
            _loc2_ = "red";
            break;
         case 2:
            _loc2_ = "yellow";
            break;
         case 3:
            _loc2_ = "blue";
      }
      this["light" + (current_slot + 1)].gotoAndPlay(_loc2_);
      this["slot" + (current_slot + 1)].gotoAndStop(_loc2_);
      current_slot++;
   }
};
shootGem = function()
{
   var _loc3_ = 0;
   var _loc5_ = 0;
   var _loc4_ = 0;
   var _loc1_ = 0;
   while(_loc1_ < 3)
   {
      if(gem_slots[_loc1_] == 1)
      {
         _loc3_ = _loc3_ + 1;
      }
      else if(gem_slots[_loc1_] == 2)
      {
         _loc5_ = _loc5_ + 1;
      }
      else if(gem_slots[_loc1_] == 3)
      {
         _loc4_ = _loc4_ + 1;
      }
      _loc1_ = _loc1_ + 1;
   }
   var _loc6_ = _loc3_ + "" + _loc5_ + "" + _loc4_;
   var _loc2_ = -1;
   _loc1_ = 0;
   while(_loc1_ < gemTable.length)
   {
      if(gemTable[_loc1_] == _loc6_)
      {
         _loc2_ = _loc1_ + 1;
         break;
      }
      _loc1_ = _loc1_ + 1;
   }
   var _loc9_;
   var _loc8_;
   var _loc7_;
   var _loc10_;
   if(_loc2_ != -1)
   {
      _loc9_ = random(190) + 10;
      _loc8_ = pool.getGem(_loc2_);
      if(_loc8_ != -1)
      {
         _loc9_ = _loc8_._x + (Math.floor(Math.random() * 2) != 0 ? Math.floor(Math.random() * -4) : Math.floor(Math.random() * 4));
      }
      _loc7_ = pool.undermask.attachMovie("s8_gem","gem" + pool.undermask.getNextHighestDepth(),pool.undermask.getNextHighestDepth());
      _loc7_._x = _loc9_;
      _loc7_._y = 195;
      _loc7_.dir = "up";
      _loc7_.speed = 35;
      _loc7_.gemtype = _loc2_;
      _loc7_.targetgem = _loc8_;
      _loc10_ = pool.attachMovie("s8_shoot","effect" + pool.getNextHighestDepth(),pool.getNextHighestDepth());
      _loc10_._x = _loc9_;
      _loc10_._y = 200;
      completeGem.gotoAndPlay("shoot");
   }
   else
   {
      hitMe();
      completeGem.gotoAndPlay("fail");
   }
   resetGems();
};
resetGems = function()
{
   gem_slots[0] = 0;
   gem_slots[1] = 0;
   gem_slots[2] = 0;
   slot1.gotoAndStop("empty");
   slot2.gotoAndStop("empty");
   slot3.gotoAndStop("empty");
   current_slot = 0;
};
