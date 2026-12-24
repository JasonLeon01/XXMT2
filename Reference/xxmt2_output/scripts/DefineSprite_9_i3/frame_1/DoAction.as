useme = function()
{
   _root.key.rkey++;
   _root.showMsgBox("取得红钥匙");
   if(_root.key.rkey > 9)
   {
      _root.getAchievement("nachieve",10);
   }
   _root.chgrid("f3",idx,idy);
};
