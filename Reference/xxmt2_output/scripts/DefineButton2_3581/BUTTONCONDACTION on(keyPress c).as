on(keyPress "c"){
   _parent.useskill = 1;
   _root.sfx.gotoAndPlay("cancel");
   gotoAndStop("ok");
   play();
}
