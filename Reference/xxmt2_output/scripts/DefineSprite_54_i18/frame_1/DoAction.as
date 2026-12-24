useme = function()
{
   _root.machar.mylv++;
   _root.machar.myhp += 400;
   _root.machar.myatk += 5;
   _root.machar.mydef += 5;
   _root.showMsgBox("跃进之翼，提升一个等级");
   if(_root.machar.myhp < 200)
   {
      _root.getAchievement("gachieve",6);
   }
   _root.chgrid("f3",idx,idy);
};
