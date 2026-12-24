useme = function()
{
   if(_root.machar.ki <= 4)
   {
      _root.machar.ki++;
   }
   else
   {
      _root.machar.charge = _root.machar.maxcharge;
   }
   _root.showMsgBox("取得亡灵之火, 气息回复。");
   _root.chgrid("f3",idx,idy);
};
