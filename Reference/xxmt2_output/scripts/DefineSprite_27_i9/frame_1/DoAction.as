useme = function()
{
   _root.showMsgBox("使用火酒，回复衰弱状态");
   if(_root.machar.mysta == "衰弱")
   {
      _root.machar.weakMe(-1);
      _root.machar.mysta = "正常";
   }
   _root.chgrid("f3",idx,idy);
};
