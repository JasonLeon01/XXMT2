on(keyPress "<Left>"){
   _root.saved = false;
   if(control == "normal")
   {
      _root.me.gotoAndPlay("leftwalk");
      moveme(-1,0);
   }
   else if(control == "detail")
   {
      _root.dlist.prevPage();
   }
   else if(control == "looking")
   {
      _root.infolist.prevInfo();
   }
   else if(control == "detail2")
   {
      _root.dlist.findPrev();
   }
   else if(control == "saving")
   {
      if(sp.mypage.usetype == "load")
      {
         _root.sfx.gotoAndPlay("option");
         sp.mypage.prevFrame();
      }
   }
   else if(_root.control == "transferring")
   {
      wreg.changeValue(50);
   }
   else if(_root.control == "battle")
   {
      if(_root.prinstate.effect == 1)
      {
         _root.battle.selectsword.prevSkill();
      }
      else if(_root.prinstate.effect == 2)
      {
         _root.battle.selectshield.prevSkill();
      }
   }
   else if(_root.control == "viewachievement")
   {
      _root.wachievement.prevAchievement();
   }
   else if(_root.control == "flying")
   {
      flist.prevVersion();
   }
}
