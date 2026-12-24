useme = function()
{
   _root.showMsgBox("取得魔力之源");
   _root.enableEvent("itemlist",7);
   _root.triniti_state.updateUI();
   if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
   {
      _root.getAchievement("nachieve",6);
   }
   _root.chgrid("f3",idx,idy);
};
