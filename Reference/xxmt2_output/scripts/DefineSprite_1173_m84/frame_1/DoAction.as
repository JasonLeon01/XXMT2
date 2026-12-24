fight = function()
{
   var _loc2_ = _root.monsterNormalHit();
   var _loc3_;
   if(_loc2_ != -1)
   {
      switch(skillTurn)
      {
         case 0:
            _root.battle.tmptir += 8;
            break;
         case 1:
            _root.subKi(_root.battle,30);
            break;
         case 2:
            _loc3_ = Math.round(_loc2_ / 5);
            _root.battle.mtmphp += _loc3_;
            _root.showHeal(_loc3_,_root.battle.monpic._x,_root.battle.monpic._y);
      }
   }
   skillTurn = (skillTurn + 1) % 3;
};
die = function()
{
   _root.chgrid("i18",2,2);
   _root.chgrid("i18",2,3);
   _root.chgrid("i18",2,4);
   _root.chgrid("f3",2,6);
};
myname = "魔剑之西泽";
myhp = 3000;
myatk = 2019;
mydef = 1479;
maxcharge = 0;
myatktype = "g1";
mytimes = 1;
mygold = 0;
myexp = 0;
skillTurn = 0;
special = "剑大师";
effect = "顺序使出剑技: 天灵>流石>深红\n天灵: 主角被击中后会增加疲劳\n流石: 主角被击中后会减少气息\n深红: 伤害的五分一会回复到身上";
