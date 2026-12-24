active_bomb = new Array();
bomb_id = 0;
redTarget = -1;
blueTarget = -1;
greenTarget = -1;
maxbomb = 8;
t = _root.battle;
maxhp = t.mtmphp;
damage = _root.battle.grid.myatk;
timer = 0;
hitMon = function()
{
   var _loc3_ = 1;
   _root.showDmg(_loc3_,t.monpic._x - 16,t.monpic._y + 20);
   t.mtmphp -= _loc3_;
   if(t.mtmphp <= 0)
   {
      t.mtmphp = 0;
      _parent.gotoAndPlay("dis");
   }
};
hitMe = function(shooter)
{
   _parent.bombEffect.gotoAndPlay("hit");
   var _loc4_;
   if(shooter != "")
   {
      _loc4_ = this.attachMovie("bomb_me","bomb_me" + this.getNextHighestDepth(),this.getNextHighestDepth());
      _loc4_._x = _parent[shooter]._x - 30;
      _loc4_._y = _parent[shooter]._y - 20;
   }
   _root.showDmg(damage,t.mypic._x - 16,t.mypic._y + 20);
   t.tmphp -= damage;
   _parent.getbonus -= damage;
   if(t.tmphp <= 0)
   {
      t.tmphp = 0;
      _parent.gotoAndPlay("dis");
   }
};
getBombId = function()
{
   return bomb_id++;
};
addBomb = function(bomb)
{
   active_bomb.push(bomb);
};
removeBomb = function(id)
{
   var _loc1_ = 0;
   while(_loc1_ < active_bomb.length)
   {
      if(active_bomb[_loc1_].id == id)
      {
         if(bombTarget.id == active_bomb[_loc1_].id)
         {
            bombTarget = -1;
         }
         active_bomb.splice(_loc1_,1);
         return true;
      }
      _loc1_ = _loc1_ + 1;
   }
   return -1;
};
getBombById = function(id)
{
   var _loc1_ = 0;
   while(_loc1_ < active_bomb.length)
   {
      if(active_bomb[_loc1_].id == id)
      {
         return active_bomb[_loc1_];
      }
      _loc1_ = _loc1_ + 1;
   }
   return -1;
};
getBombCount = function()
{
   return random(2) + 3 - 2 * Math.round(t.mtmphp / maxhp);
};
getAliveTimer = function()
{
   return 70 + 60 * Math.round(t.mtmphp / maxhp) + random(20);
};
getBombByType = function(type)
{
   var _loc1_ = 0;
   while(_loc1_ < active_bomb.length)
   {
      if(active_bomb[_loc1_].bombType == type && active_bomb[_loc1_].count > 0)
      {
         return active_bomb[_loc1_];
      }
      _loc1_ = _loc1_ + 1;
   }
   return -1;
};
attack = function(type)
{
   var _loc5_ = "";
   var _loc4_ = "";
   var _loc3_ = "";
   switch(type)
   {
      case 1:
         _loc5_ = "red_blast";
         _loc4_ = "red_shooter";
         _loc3_ = "redTarget";
         break;
      case 2:
         _loc5_ = "green_blast";
         _loc4_ = "green_shooter";
         _loc3_ = "greenTarget";
         break;
      case 3:
         _loc5_ = "blue_blast";
         _loc4_ = "blue_shooter";
         _loc3_ = "blueTarget";
   }
   var _loc6_;
   if(this[_loc3_] == -1)
   {
      this[_loc3_] = getBombByType(type);
      if(this[_loc3_] == -1)
      {
         hitMe(_loc4_);
      }
      else
      {
         _loc6_ = this.attachMovie(_loc5_,"blast" + this.getNextHighestDepth(),this.getNextHighestDepth());
         _loc6_._x = _parent[_loc4_]._x - 10;
         _loc6_._y = _parent[_loc4_]._y - 10;
         this[_loc3_].destroyMe(1);
      }
   }
   else
   {
      _loc6_ = this.attachMovie(_loc5_,"blast" + this.getNextHighestDepth(),this.getNextHighestDepth());
      _loc6_._x = _parent[_loc4_]._x - 10;
      _loc6_._y = _parent[_loc4_]._y - 10;
      this[_loc3_].destroyMe(1);
   }
};
