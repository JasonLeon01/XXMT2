useme = function()
{
   _root.machar.myhp = Math.round(_root.machar.myhp * 1.5);
   _root.showMsgBox("使用圣水，体力1.5倍。");
   if(_root.checkEvent("nachieve",28))
   {
      _root.getAchievement("nachieve",29);
   }
   else
   {
      _root.getAchievement("nachieve",28);
   }
   _root.chgrid("f3",idx,idy);
};
