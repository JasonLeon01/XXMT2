on(keyPress "<Enter>"){
   if(_root.wtower == "m")
   {
      if(_root.needmo1 <= _root.key.money)
      {
         _root.key.money -= _root.needmo1;
         _root.needmo1++;
         _root.machar.mydef += adddf;
         update();
         _root.sfx.gotoAndPlay("buy");
      }
      else
      {
         _root.sfx.gotoAndPlay("error");
      }
   }
   else if(_root.wtower == "r")
   {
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
}
