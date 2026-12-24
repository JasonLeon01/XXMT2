useme = function()
{
   _root.showMsgBox("使用高级伤药, 体力+400");
   if(_root.machar.myhp < 300)
   {
      _root.getAchievement("gachieve",4);
   }
   _root.machar.myhp += 400;
   _root.chgrid("f3",idx,idy);
};
