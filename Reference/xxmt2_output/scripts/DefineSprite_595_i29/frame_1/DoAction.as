useme = function()
{
   if(_root.checkEvent("itemlist",3))
   {
      _root.key.swater++;
      _root.showMsgBox("取得高级草药精华, 放在冒险袋中。");
   }
   else
   {
      _root.machar.myhp += 180;
      if(_root.machar.mysta == "衰弱")
      {
         _root.machar.weakMe(-1);
         _root.machar.mysta = "正常";
      }
      _root.showMsgBox("使用高级草药精华, 体力+180, 回复衰弱。");
   }
   _root.chgrid("f3",idx,idy);
};
