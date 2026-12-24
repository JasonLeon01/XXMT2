useme = function()
{
   _root.showMsgBox("取得贤者结界之魔法书。按 h 可进行装备。");
   if(_root.shield[0] == 0 && _root.shield[1] == 0 && _root.shield[2] == 0 && _root.shield[3] == 0 && _root.shield[4] == 0)
   {
      _root.getAchievement("nachieve",27);
   }
   _root.machar.mydef += 5;
   _root.cridef -= 6;
   _root.shield[4] = 100;
   if(_root.shield[0] > 0 && _root.shield[1] > 0 && _root.shield[2] > 0 && _root.shield[3] > 0 && _root.shield[4] > 0)
   {
      _root.getAchievement("nachieve",8);
   }
   _root.chgrid("f3",idx,idy);
};
