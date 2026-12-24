var rank_content = function(rank)
{
   var _loc2_ = 0;
   while(_loc2_ < 5)
   {
      if(_loc2_ < rank.length)
      {
         this["rank" + (_loc2_ + 1)].rank(rank[_loc2_],_loc2_ + 1);
         this["rank" + (_loc2_ + 1)]._visible = true;
      }
      else
      {
         this["rank" + (_loc2_ + 1)]._visible = false;
      }
      _loc2_ = _loc2_ + 1;
   }
};
