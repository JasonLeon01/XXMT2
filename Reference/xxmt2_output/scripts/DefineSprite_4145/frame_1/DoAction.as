showUpdate = function()
{
   var _loc2_ = true;
   if(_root.wtower == "m")
   {
      tower = "主塔";
   }
   else if(_root.wtower == "r")
   {
      tower = "魔塔";
   }
   else if(_root.wtower == "s")
   {
      tower = "侧塔";
   }
   else if(_root.wtower == "x")
   {
      tower = "密";
      _loc2_ = false;
   }
   else if(_root.wtower == "o")
   {
      tower = "城";
      _loc2_ = false;
   }
   else if(_root.wtower == "p")
   {
      tower = "皇";
      _loc2_ = false;
   }
   else if(_root.wtower == "z")
   {
      tower = "白银";
   }
   if(_loc2_)
   {
      floor = _root.wf + "F";
   }
   else if(_root.wtower == "x")
   {
      floor = "室";
   }
   else if(_root.wtower == "o")
   {
      floor = "外";
   }
   else if(_root.wtower == "p")
   {
      floor = "宫";
   }
};
showUpdate();
