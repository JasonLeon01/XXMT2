on(keyPress "<Up>"){
   _root.saved = false;
   if(control == "normal")
   {
      _root.me.gotoAndPlay("backwalk");
      moveme(0,-1);
   }
   else if(_root.control == "selecting")
   {
      prevOption(selectw);
   }
   else if(_root.control == "flying")
   {
      flist.upStage();
   }
   else if(control == "saving")
   {
      sp.mypage.prevData();
   }
   else if(control == "usingbag")
   {
      wbag.goPrev();
   }
}
