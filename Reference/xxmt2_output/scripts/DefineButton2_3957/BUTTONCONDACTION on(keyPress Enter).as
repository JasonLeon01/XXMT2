on(keyPress "<Enter>"){
   if(_root.key.slimegold >= 1)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.slimegold--;
      _root.machar.myhp += 400;
      updateInv();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
