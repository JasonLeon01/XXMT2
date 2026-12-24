gems = new Array();
addGem = function(gem)
{
   gems.push(gem);
};
removeGem = function(gem)
{
   var _loc1_ = 0;
   while(_loc1_ < gems.length)
   {
      if(gems[_loc1_] === gem)
      {
         gems.splice(_loc1_,1);
         break;
      }
      _loc1_ = _loc1_ + 1;
   }
};
getGem = function(gem)
{
   var _loc1_ = 0;
   while(_loc1_ < gems.length)
   {
      if(gems[_loc1_].gemtype == gem)
      {
         return gems[_loc1_];
      }
      _loc1_ = _loc1_ + 1;
   }
   return -1;
};
createGem = function()
{
   var _loc2_ = random(7) + 1;
   var _loc1_ = undermask.attachMovie("s8_gem","gem" + undermask.getNextHighestDepth(),undermask.getNextHighestDepth());
   _loc1_._x = random(190) + 10;
   _loc1_._y = -10;
   _loc1_.dir = "down";
   _loc1_.gemtype = _loc2_;
};
getSpeed = function()
{
   return 2;
};
