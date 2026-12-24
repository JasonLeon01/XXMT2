useme = function()
{
   _root.showMsgBox("使用解毒剂，回复中毒状态");
   if(_root.machar.mysta == "中毒")
   {
      _root.machar.mysta = "正常";
      _root.poisondmg = 0;
   }
   _root.chgrid("f3",idx,idy);
};
