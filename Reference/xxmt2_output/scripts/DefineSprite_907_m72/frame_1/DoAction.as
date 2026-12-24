fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.srand(100) < 60)
      {
         _root.downStat("mypic","tmpatk",effatk);
         _root.downStat("mypic","tmpdef",5);
      }
   }
};
die = function()
{
};
myname = "皇室枪兵";
myhp = 1390;
myatk = 1700;
mydef = 1523;
maxcharge = 130;
myatktype = "g10";
mytimes = 1;
mygold = 111;
myexp = 12;
effatk = 20;
special = "压制";
effect = "攻击会减低主角攻击力。";
