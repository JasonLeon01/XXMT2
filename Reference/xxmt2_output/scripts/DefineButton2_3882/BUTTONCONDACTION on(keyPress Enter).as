on(keyPress "<Enter>"){
   if(_root.key.money >= 190)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.triggerEvent("manevent",10);
      _root.key.money -= 190;
      _root.machar.myexp += 190;
      _root.showMsgBox("经验值+190");
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
