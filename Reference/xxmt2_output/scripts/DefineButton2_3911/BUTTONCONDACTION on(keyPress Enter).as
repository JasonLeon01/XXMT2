on(keyPress "<Enter>"){
   if(_root.key.bkey > 0)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money += 50;
      _root.key.bkey--;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
