useme = function()
{
   _root.prinstate.mydef += 5;
   _root.showMsgBox("取得神之护符, 公主魔法防守+5");
   if(_root.prinstate.mydef > 260)
   {
      _root.getAchievement("nachieve",23);
   }
   _root.chgrid("f3",idx,idy);
};
