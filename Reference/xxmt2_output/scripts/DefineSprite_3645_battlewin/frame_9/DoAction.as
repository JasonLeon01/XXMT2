if(tmptimes <= 0)
{
   if(mtmptimes >= 0)
   {
      if(grid.getTimes() == undefined)
      {
         mtmptimes = grid.mytimes;
      }
      else
      {
         mtmptimes = grid.getTimes();
      }
   }
   gotoAndStop("monsturn");
   play();
}
else
{
   gotoAndStop("myturn");
   play();
}
