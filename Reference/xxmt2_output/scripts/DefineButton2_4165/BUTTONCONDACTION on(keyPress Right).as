on(keyPress "<Right>"){
   _root.saved = false;
   if(control == "normal")
   {
      _root.me.gotoAndPlay("rightwalk");
      moveme(1,0);
   }
   else if(control == "detail")
   {
      _root.dlist.nextPage();
   }
   else if(control == "looking")
   {
      _root.infolist.nextInfo();
   }
   else if(control == "detail2")
   {
      _root.dlist.findNext();
   }
   else if(control == "saving")
   {
      if(sp.mypage.usetype == "save")
      {
         _root.sfx.gotoAndPlay("option");
         sp.mypage.nextFrame();
      }
   }
   else if(_root.control == "transferring")
   {
      wreg.changeValue(-50);
   }
   else if(_root.control == "battle")
   {
      if(_root.prinstate.effect == 1)
      {
         _root.battle.selectsword.nextSkill();
      }
      else if(_root.prinstate.effect == 2)
      {
         _root.battle.selectshield.nextSkill();
      }
   }
   else if(_root.control == "viewachievement")
   {
      _root.wachievement.nextAchievement();
   }
   else if(_root.control == "flying")
   {
      flist.nextVersion();
   }
}
