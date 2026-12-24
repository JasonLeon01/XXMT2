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
   return _root.srand(3) + 2;
};
myname = "史莱姆阿修罗";
myhp = 1440;
myatk = 1579;
mydef = 1211;
maxcharge = 110;
myatktype = "g29";
mytimes = 1;
mygold = 97;
myexp = 11;
efftired = 4;
special = "狂战士之拳";
effect = "随机攻击次数(2-5)，\n且主角被击中后会增加疲劳。";
