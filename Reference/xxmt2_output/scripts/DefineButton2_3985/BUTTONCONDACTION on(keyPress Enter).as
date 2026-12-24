on(keyPress "<Enter>"){
   if(_root.key.money >= 300)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.triggerEvent("manevent",11);
      _root.key.money -= 300;
      _root.key.wwater += 10;
      _root.showMsgBox("十支草药精华。");
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
