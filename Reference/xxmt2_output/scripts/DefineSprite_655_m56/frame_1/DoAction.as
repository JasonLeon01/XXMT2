fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      _root.battle.tmptir += efftired;
   }
};
die = function()
{
};
getTimes = function()
{
   return _root.srand(2) + 1;
};
myname = "四手史莱姆人";
myhp = 280;
myatk = 234;
mydef = 164;
maxcharge = 52;
myatktype = "g8";
mytimes = 1;
mygold = 36;
myexp = 4;
efftired = 1;
special = "狂暴之拳";
effect = "随机攻击次数(1-3)，\n且主角被击中后会增加疲劳。";
