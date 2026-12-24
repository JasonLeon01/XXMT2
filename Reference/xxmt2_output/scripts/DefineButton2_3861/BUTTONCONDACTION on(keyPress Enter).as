on(keyPress "<Enter>"){
   if(_root.key.money >= yprice)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money -= yprice;
      _root.key.ykey++;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
