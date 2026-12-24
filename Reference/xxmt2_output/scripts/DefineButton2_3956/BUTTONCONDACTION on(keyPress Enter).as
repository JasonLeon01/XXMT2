on(keyPress "<Enter>"){
   if(_root.key.slimesilver >= 1)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.slimesilver--;
      _root.machar.myhp += 200;
      updateInv();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
