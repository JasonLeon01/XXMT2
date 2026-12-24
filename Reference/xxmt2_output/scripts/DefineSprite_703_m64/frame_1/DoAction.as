fight = function()
{
   if(_root.monsterNormalHit() > _root.battle.mtmpatk - _root.battle.tmpdef)
   {
      if(_root.battle.ki > 0)
      {
         _root.battle.ki--;
      }
      else
      {
         _root.battle.charge = 0;
      }
   }
};
die = function()
{
};
myname = "斗神‧高巴";
myhp = 2110;
myatk = 1287;
mydef = 1010;
maxcharge = 90;
myatktype = "g36";
mytimes = 1;
mygold = 800;
myexp = 190;
special = "神气合一";
effect = "被它的会心一击击中时，主角的气息会减去一格。";
