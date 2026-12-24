useme = function()
{
   _root.showMsgBox("取得流石之剑技书。按 W 可进行装备。");
   if(_root.sword[0] == 0 && _root.sword[1] == 0 && _root.sword[2] == 0 && _root.sword[3] == 0 && _root.sword[4] == 0)
   {
      _root.getAchievement("nachieve",26);
   }
   _root.machar.myatk += 5;
   _root.criatk += 6;
   _root.sword[1] = 20;
   if(_root.sword[0] > 0 && _root.sword[1] > 0 && _root.sword[2] > 0 && _root.sword[3] > 0 && _root.sword[4] > 0)
   {
      _root.getAchievement("nachieve",7);
   }
   _root.chgrid("f3",idx,idy);
};
