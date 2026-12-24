fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if((_root.machar.mysta == "正常" || _root.machar.mysta == "衰弱") && _root.srand(100) < 10)
      {
         _root.machar.weakMe(effweak);
      }
   }
};
die = function()
{
};
myname = "触手魔物";
myhp = 600;
myatk = 1634;
mydef = 1616;
maxcharge = 100;
myatktype = "g8";
mytimes = 6;
mygold = 105;
myexp = 11;
effweak = 4;
special = "麻痹触手";
effect = "一回合六次攻击。攻击有机会使主角衰弱。";
