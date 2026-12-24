fight = function()
{
   if(_root.monsterSuperMagic() > 0)
   {
      if(_root.battle.mtmptir > 1)
      {
         _root.battle.mtmptir -= 1;
      }
      else
      {
         _root.battle.mtmptir = 0;
      }
   }
};
die = function()
{
};
myname = "魔法师元帅";
myhp = 737;
myatk = 155;
mydef = 402;
maxcharge = 110;
myatktype = "g22";
mytimes = 1;
mygold = 57;
myexp = 6;
special = "风秘术";
effect = "全体魔法攻击，攻击会回复自身的疲倦。";
