goPrev = function()
{
   if(mystate == "normal")
   {
      if(which == 1)
      {
         _root.sfx.gotoAndPlay("option");
         carrow._y -= 32;
         which = 0;
      }
   }
   else if(mystate == "choosing")
   {
      if(who > 0)
      {
         _root.sfx.gotoAndPlay("option");
         who--;
         updateEff();
         selection._y -= 32;
      }
   }
};
goNext = function()
{
   if(mystate == "normal")
   {
      if(which == 0)
      {
         _root.sfx.gotoAndPlay("option");
         carrow._y += 32;
         which = 1;
      }
   }
   else if(mystate == "choosing")
   {
      if(who < 2)
      {
         _root.sfx.gotoAndPlay("option");
         who++;
         updateEff();
         selection._y += 32;
      }
   }
};
updateEff = function()
{
   if(which == 0)
   {
      if(who == 0)
      {
         effect = "体力+80，回复中毒";
      }
      else if(who == 1)
      {
         effect = "体力+80";
      }
      else
      {
         effect = "不使用";
      }
   }
   else if(which == 1)
   {
      if(who == 0)
      {
         effect = "体力+180，回复衰弱";
      }
      else if(who == 1)
      {
         effect = "体力+180";
      }
      else
      {
         effect = "不使用";
      }
   }
};
selection._visible = false;
who = 0;
which = 0;
wwater = _root.key.wwater;
swater = _root.key.swater;
effect = "";
mystate = "normal";
