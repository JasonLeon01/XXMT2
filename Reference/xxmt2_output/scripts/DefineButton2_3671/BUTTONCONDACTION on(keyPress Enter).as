on(keyPress "<Enter>"){
   if(mystate == "normal")
   {
      if(which == 0)
      {
         if(wwater > 0)
         {
            updateEff();
            _root.sfx.gotoAndPlay("cancel");
            mystate = "choosing";
            selection._visible = true;
         }
         else
         {
            _root.sfx.gotoAndPlay("error");
         }
      }
      else if(swater > 0)
      {
         updateEff();
         _root.sfx.gotoAndPlay("cancel");
         mystate = "choosing";
         selection._visible = true;
      }
      else
      {
         _root.sfx.gotoAndPlay("error");
      }
   }
   else if(mystate == "choosing")
   {
      if(which == 0)
      {
         if(who == 0 && wwater > 0)
         {
            _root.sfx.gotoAndPlay("regen");
            _root.machar.myhp += 80;
            if(_root.machar.mysta == "中毒")
            {
               _root.machar.mysta = "正常";
               _root.poisondmg = 0;
            }
            wwater--;
         }
         else if(who == 1 && wwater > 0)
         {
            _root.sfx.gotoAndPlay("regen");
            _root.prinstate.myhp += 80;
            wwater--;
         }
         else
         {
            mystate = "normal";
            selection._visible = false;
            selection._x = me._x;
            selection._y = me._y;
            effect = "";
            who = 0;
            _root.sfx.gotoAndPlay("cancel");
         }
      }
      else if(which == 1)
      {
         if(who == 0 && swater > 0)
         {
            _root.sfx.gotoAndPlay("regen");
            _root.machar.myhp += 180;
            if(_root.machar.mysta == "衰弱")
            {
               _root.machar.weakMe(-1);
               _root.machar.mysta = "正常";
            }
            swater--;
         }
         else if(who == 1 && swater > 0)
         {
            _root.sfx.gotoAndPlay("regen");
            _root.prinstate.myhp += 180;
            swater--;
         }
         else
         {
            mystate = "normal";
            selection._visible = false;
            selection._x = me._x;
            selection._y = me._y;
            effect = "";
            who = 0;
            _root.sfx.gotoAndPlay("cancel");
         }
      }
   }
}
