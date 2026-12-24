updatePool = function()
{
   var _loc6_;
   var _loc3_;
   var _loc7_;
   if(numofball > 0)
   {
      numofball--;
      _loc6_ = ballstr.split(",");
      this[_loc6_[0]].gotoAndPlay("die");
      _loc3_ = 1;
      while(_loc3_ < _loc6_.length - 1)
      {
         this[_loc6_[_loc3_]].moveNext();
         _loc3_ = _loc3_ + 1;
      }
      ballstr = ballstr.slice(ballstr.indexOf(",") + 1);
      if(smallballstr.length > 1)
      {
         _loc7_ = smallballstr.split(",");
         this[_loc7_[0]].gotoAndPlay("die");
         _loc3_ = 1;
         while(_loc3_ < _loc7_.length)
         {
            this[_loc7_[_loc3_]].moveNext();
            _loc3_ = _loc3_ + 1;
         }
         smallballstr = smallballstr.slice(smallballstr.indexOf(",") + 1);
      }
   }
   var _loc5_;
   var _loc4_;
   if(numofball < _parent.commands.length)
   {
      _loc3_ = numofball;
      while(_loc3_ < 5)
      {
         numofball++;
         _loc5_ = "ball" + this.getNextHighestDepth();
         _loc4_ = this.attachMovie("special3ball",_loc5_,this.getNextHighestDepth());
         _loc4_._x = 200 + 40 * _loc3_;
         _loc4_.myid = _loc3_;
         _loc4_.word = _parent.commands.charAt(_loc3_);
         ballstr += _loc5_ + ",";
         _loc3_ = _loc3_ + 1;
      }
   }
};
initPool = function()
{
   numofsmallball = _parent.commands.length - 5;
   smallballstr = "";
   var _loc3_;
   var _loc5_;
   var _loc4_;
   if(numofsmallball > 0)
   {
      _loc3_ = 0;
      while(_loc3_ < numofsmallball)
      {
         _loc5_ = "sball" + this.getNextHighestDepth();
         _loc4_ = this.attachMovie("special3smallball",_loc5_,this.getNextHighestDepth());
         _loc4_._x = 15 * _loc3_ * -1;
         _loc4_._y = 45;
         _loc4_.myid = _loc3_;
         smallballstr += _loc5_ + ",";
         _loc3_ = _loc3_ + 1;
      }
      smallballstr = smallballstr.substr(0,-1);
   }
};
clearPool = function()
{
   numofball = 0;
   var _loc3_ = ballstr.split(",");
   this[_loc3_[0]];
   var _loc2_ = 0;
   while(_loc2_ < _loc3_.length - 1)
   {
      this[_loc3_[_loc2_]].gotoAndPlay("die");
      _loc2_ = _loc2_ + 1;
   }
   ballstr = "";
   var _loc4_ = smallballstr.split(",");
   _loc2_ = 0;
   while(_loc2_ < _loc4_.length)
   {
      this[_loc4_[_loc2_]].gotoAndPlay("die");
      _loc2_ = _loc2_ + 1;
   }
   smallballstr = "";
};
numofball = 0;
ballstr = "";
initPool();
updatePool();
