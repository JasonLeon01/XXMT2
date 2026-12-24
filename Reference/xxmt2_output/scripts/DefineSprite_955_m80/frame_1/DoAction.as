fight = function()
{
   var _loc2_ = _root.monsterSuperMagic();
   if(_loc2_ > 0)
   {
      _root.battle.mtmphp += Math.round(_loc2_ / 2);
      _root.showHeal(Math.round(_loc2_ / 2),_root.battle.monpic._x,_root.battle.monpic._y - 10);
   }
};
die = function()
{
};
myname = "血使者";
myhp = 1900;
myatk = 280;
mydef = 1241;
maxcharge = 150;
myatktype = "g28";
mytimes = 1;
mygold = 140;
myexp = 15;
special = "血秘术";
effect = "血魔法全体攻击。攻击总伤害的一半会回复在身上。";
