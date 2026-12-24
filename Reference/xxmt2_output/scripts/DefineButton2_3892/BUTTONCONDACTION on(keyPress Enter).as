on(keyPress "<Enter>"){
   if(_root.machar.myhp > mesub && mesub > 0)
   {
      _root.sfx.gotoAndPlay("regen");
      _root.prinstate.myhp += prinadd;
      _root.machar.myhp -= mesub;
      prinadd = 0;
      mesub = 0;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
