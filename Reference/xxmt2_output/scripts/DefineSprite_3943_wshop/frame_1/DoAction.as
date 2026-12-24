if(_root.wtower == "m")
{
   update = function()
   {
      welcome = "如果你能给我 " + _root.needmo1 + " 金币，\n我便能满足你一个要求。";
   };
   addhp = 400;
   addat = 3;
   adddf = 3;
}
else if(_root.wtower == "r")
{
   update = function()
   {
      welcome = "如果你能给我 " + _root.needmo2 + " 金币，\n我便能满足你一个要求。";
   };
   addhp = 800;
   addat = 6;
   adddf = 6;
}
opt1 = "体力+" + addhp;
opt2 = "攻击+" + addat;
opt3 = "防御+" + adddf;
update();
stop();
