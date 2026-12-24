on(keyPress "<Enter>"){
   if(_root.key.money >= cost && _root.machar.mysta == "中毒")
   {
      _root.sfx.gotoAndPlay("buy");
      _root.key.money -= cost;
      _root.poisondmg = 0;
      _root.machar.mysta = "正常";
      _root.showMsgBox("已回复中毒状态。");
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
