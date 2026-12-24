changeValue = function(hp)
{
   if(prinadd + hp >= 0 && prinadd + hp <= _root.machar.myhp)
   {
      _root.sfx.gotoAndPlay("option");
      prinadd += hp;
      mesub = prinadd * 2;
   }
};
prinadd = 0;
mesub = 0;
