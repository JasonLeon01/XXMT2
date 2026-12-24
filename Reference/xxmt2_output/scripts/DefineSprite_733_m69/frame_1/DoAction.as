fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   if(_root.map["p" + (idx - 1) + "_" + (idy - 1)].maptype == "f3")
   {
      _root.chgrid("f4",idx - 1,idy - 1);
   }
   if(_root.map["p" + (idx - 1) + "_" + idy].maptype == "f3")
   {
      _root.chgrid("f4",idx - 1,idy);
   }
   if(_root.map["p" + (idx - 1) + "_" + (idy + 1)].maptype == "f3")
   {
      _root.chgrid("f4",idx - 1,idy + 1);
   }
   if(_root.map["p" + idx + "_" + (idy - 1)].maptype == "f3")
   {
      _root.chgrid("f4",idx,idy - 1);
   }
   if(_root.map["p" + idx + "_" + (idy + 1)].maptype == "f3")
   {
      _root.chgrid("f4",idx,idy + 1);
   }
   if(_root.map["p" + (idx + 1) + "_" + (idy - 1)].maptype == "f3")
   {
      _root.chgrid("f4",idx + 1,idy - 1);
   }
   if(_root.map["p" + (idx + 1) + "_" + idy].maptype == "f3")
   {
      _root.chgrid("f4",idx + 1,idy);
   }
   if(_root.map["p" + (idx + 1) + "_" + (idy + 1)].maptype == "f3")
   {
      _root.chgrid("f4",idx + 1,idy + 1);
   }
};
myname = "烈焰丧尸";
changeme = "f4";
myhp = 1097;
myatk = 1024;
mydef = 789;
myatktype = "g40";
mytimes = 1;
mygold = 80;
myexp = 8;
maxcharge = 100;
special = "烈焰身体";
effect = "死后四周的地上会被焦成一片溶岩。";
