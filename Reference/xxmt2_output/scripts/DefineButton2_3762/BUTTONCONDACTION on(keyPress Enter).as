on(keyPress "<Enter>"){
   if(_root.key.money >= cost && _root.machar.mysta == "衰弱")
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money -= cost;
      _root.machar.mysta = "正常";
      _root.machar.weakMe(-1);
      _root.showMsgBox("已回复衰弱状态。");
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
