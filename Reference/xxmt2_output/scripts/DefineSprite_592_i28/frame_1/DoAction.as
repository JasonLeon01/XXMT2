useme = function()
{
   if(_root.checkEvent("itemlist",3))
   {
      _root.key.wwater++;
      _root.showMsgBox("取得草药精华, 放在冒险袋中。");
   }
   else
   {
      _root.machar.myhp += 80;
      if(_root.machar.mysta == "中毒")
      {
         _root.machar.mysta = "正常";
         _root.poisondmg = 0;
      }
      _root.showMsgBox("使用草药精华, 体力+80, 回复中毒。");
   }
   _root.chgrid("f3",idx,idy);
};
