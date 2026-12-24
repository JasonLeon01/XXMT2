fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   _root.blocking = _root.blocking - 1;
   if(_root.blocking == 0)
   {
      _root.canfly = 1;
   }
};
myname = "邪眼史莱姆";
myhp = 932;
myatk = 621;
mydef = 404;
maxcharge = 70;
myatktype = "g33";
mytimes = 1;
mygold = 55;
myexp = 6;
special = "邪眼";
effect = "主角不能使用黄金之羽根。";
if(maptype != undefined)
{
   _root.blocking++;
   _root.canfly = 0;
}
