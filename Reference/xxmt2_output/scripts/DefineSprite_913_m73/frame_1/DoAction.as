fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.srand(100) < 40)
      {
         _root.downStat("mypic","tmpdef",effdef);
      }
   }
};
die = function()
{
};
myname = "皇室剑士";
myhp = 1108;
myatk = 1393;
mydef = 1339;
maxcharge = 90;
myatktype = "g42";
mytimes = 1;
mygold = 88;
myexp = 10;
effdef = 12;
special = "破甲刃";
effect = "攻击会减低主角防御力。";
