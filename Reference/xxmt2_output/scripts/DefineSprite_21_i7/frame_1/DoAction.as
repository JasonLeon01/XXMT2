useme = function()
{
   _root.showMsgBox("使用伤药, 体力+150");
   if(_root.machar.myhp < 300)
   {
      _root.getAchievement("gachieve",4);
   }
   _root.machar.myhp += 150;
   _root.chgrid("f3",idx,idy);
};
