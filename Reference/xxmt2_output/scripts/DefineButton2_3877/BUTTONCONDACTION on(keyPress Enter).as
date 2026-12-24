on(keyPress "<Enter>"){
   if(_root.needmo2 <= _root.key.money)
   {
      _root.key.money -= _root.needmo2;
      _root.needmo2 += 2;
      _root.machar.mydef += adddf;
      update();
      _root.sfx.gotoAndPlay("buy");
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
