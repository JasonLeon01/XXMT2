on(keyPress "<Enter>"){
   if(_root.key.money >= 50)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.triggerEvent("manevent",6);
      _root.key.money -= 50;
      if(_root.machar.myhp < 200)
      {
         _root.getAchievement("gachieve",6);
      }
      _root.machar.myhp += 800;
      _root.showMsgBox("体力+800");
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
