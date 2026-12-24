on(keyPress "<Enter>"){
   if(_root.key.bigslimesilver >= 1)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.bigslimesilver--;
      _root.machar.myhp += 750;
      updateInv();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
