on(keyPress "<Enter>"){
   if(_root.key.rkey > 0)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money += 200;
      _root.key.rkey--;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
