on(keyPress "<Enter>"){
   if(_root.key.money >= 30)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money -= 30;
      _root.keynum++;
      updateInv();
      if(_root.keynum > 15)
      {
         _root.getAchievement("nachieve",20);
      }
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
