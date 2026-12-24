on(keyPress "z"){
   _parent.useskill = 2;
   _root.sfx.gotoAndPlay("cancel");
   gotoAndStop("ok");
   play();
}
