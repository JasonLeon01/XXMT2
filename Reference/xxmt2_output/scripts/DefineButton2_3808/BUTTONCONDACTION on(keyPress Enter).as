on(keyPress "<Enter>"){
   if(_root.savemetoken == "")
   {
      welcome = "你现在没有还未完成的救助！";
      _root.sfx.gotoAndPlay("cancel");
   }
   else
   {
      gotoAndStop("sharewall");
   }
}
