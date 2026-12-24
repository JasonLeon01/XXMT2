on(keyPress "<Enter>"){
   if(_root.key.money >= 50)
   {
      _root.sfx.gotoAndPlay("buy");
      _root.triggerEvent("manevent",5);
      _root.key.money -= 50;
      _root.machar.mydef += 4;
      _root.showMsgBox("取得两颗蓝宝石，防御+4");
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
