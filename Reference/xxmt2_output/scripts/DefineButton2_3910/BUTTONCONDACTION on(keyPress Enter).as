on(keyPress "<Enter>"){
   if(_root.key.ykey > 0)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money += 10;
      _root.key.ykey--;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
