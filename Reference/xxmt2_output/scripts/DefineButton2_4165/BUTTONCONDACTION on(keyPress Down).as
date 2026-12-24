on(keyPress "<Down>"){
   _root.saved = false;
   if(control == "normal")
   {
      _root.me.gotoAndPlay("frontwalk");
      moveme(0,1);
   }
   else if(_root.control == "selecting")
   {
      nextOption(selectw);
   }
   else if(_root.control == "flying")
   {
      flist.downStage();
   }
   else if(control == "saving")
   {
      sp.mypage.nextData();
   }
   else if(control == "usingbag")
   {
      wbag.goNext();
   }
}
