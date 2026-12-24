on(keyPress "<Enter>"){
   if(_root.key.bigslimegold >= 1)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.bigslimegold--;
      _root.machar.myhp += 1000;
      updateInv();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
