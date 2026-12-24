fight = function()
{
   _root.monsterMagicHit();
};
die = function()
{
   if(!(_root.prinx == idx - 1 && _root.priny == idy - 1) && _root.map["p" + (idx - 1) + "_" + (idy - 1)].maptype == "f3")
   {
      _root.chgrid("s4",idx - 1,idy - 1);
   }
   if(!(_root.currx == idx - 1 && _root.curry == idy) && _root.map["p" + (idx - 1) + "_" + idy].maptype == "f3")
   {
      _root.chgrid("s4",idx - 1,idy);
   }
   if(!(_root.prinx == idx - 1 && _root.priny == idy + 1) && _root.map["p" + (idx - 1) + "_" + (idy + 1)].maptype == "f3")
   {
      _root.chgrid("s4",idx - 1,idy + 1);
   }
   if(!(_root.currx == idx && _root.curry == idy - 1) && _root.map["p" + idx + "_" + (idy - 1)].maptype == "f3")
   {
      _root.chgrid("s4",idx,idy - 1);
   }
   if(!(_root.currx == idx && _root.curry == idy + 1) && _root.map["p" + idx + "_" + (idy + 1)].maptype == "f3")
   {
      _root.chgrid("s4",idx,idy + 1);
   }
   if(!(_root.prinx == idx + 1 && _root.priny == idy - 1) && _root.map["p" + (idx + 1) + "_" + (idy - 1)].maptype == "f3")
   {
      _root.chgrid("s4",idx + 1,idy - 1);
   }
   if(!(_root.currx == idx + 1 && _root.curry == idy) && _root.map["p" + (idx + 1) + "_" + idy].maptype == "f3")
   {
      _root.chgrid("s4",idx + 1,idy);
   }
   if(!(_root.prinx == idx + 1 && _root.priny == idy + 1) && _root.map["p" + (idx + 1) + "_" + (idy + 1)].maptype == "f3")
   {
      _root.chgrid("s4",idx + 1,idy + 1);
   }
};
myname = "极地法师";
changeme = "s4";
myhp = 868;
myatk = 155;
mydef = 720;
maxcharge = 110;
myatktype = "g26";
mytimes = 1;
mygold = 84;
myexp = 8;
special = "极寒身体，冰魔法";
effect = "死后四周的土地会被冻结成冰块。";
