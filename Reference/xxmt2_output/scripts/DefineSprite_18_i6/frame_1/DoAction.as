useme = function()
{
   _root.machar.maxcharge -= 1;
   if(_root.machar.maxcharge < _root.machar.charge)
   {
      _root.machar.charge = _root.machar.maxcharge;
   }
   _root.showMsgBox("取得绿宝石, 气息增加速度提升");
   _root.chgrid("f3",idx,idy);
};
