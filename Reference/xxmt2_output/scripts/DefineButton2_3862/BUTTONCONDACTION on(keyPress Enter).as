on(keyPress "<Enter>"){
   if(_root.key.money >= bprice)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money -= bprice;
      _root.key.bkey++;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
