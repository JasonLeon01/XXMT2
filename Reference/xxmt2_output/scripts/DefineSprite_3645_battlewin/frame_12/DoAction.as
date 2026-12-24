if(mtmptimes <= 0)
{
   if(tmptimes < 0)
   {
      tmptimes = 0;
      gotoAndStop("monsturn");
      play();
   }
   else
   {
      tmptimes = _root.machar.mytimes;
      gotoAndStop("myturn");
      play();
   }
}
else
{
   gotoAndStop("monsturn");
   play();
}
