useme = function()
{
   _root.key.ykey++;
   _root.key.bkey++;
   _root.key.rkey++;
   _root.showMsgBox("取得魔法匙, 钥匙数各+1");
   if(_root.key.rkey > 9)
   {
      _root.getAchievement("nachieve",10);
   }
   _root.chgrid("f3",idx,idy);
};
