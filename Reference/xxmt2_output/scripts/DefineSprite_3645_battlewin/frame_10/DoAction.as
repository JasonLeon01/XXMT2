if(mtmptimes >= 0)
{
   grid.fight();
   if(tmptir > 80)
   {
      _root.getAchievement("nachieve",33);
   }
   if(checkFullKi())
   {
      _root.getAchievement("nachieve",35);
   }
   mtmptimes--;
   stop();
}
else
{
   mtmptimes = 0;
}
turn++;
updateTextColor();
