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
myname = "鬼邪石";
myhp = 30;
myatk = 999;
mydef = 999;
maxcharge = 120;
myatktype = "g32";
mytimes = 1;
mygold = 99;
myexp = 9;
special = "邪眼‧硬化";
effect = "主角不能使用黄金之羽根，\n如主角攻击力比它基本防御力高时，它的攻击力及防御力会变成主角的攻击力。";
if(maptype != undefined)
{
   _root.blocking++;
   _root.canfly = 0;
}
