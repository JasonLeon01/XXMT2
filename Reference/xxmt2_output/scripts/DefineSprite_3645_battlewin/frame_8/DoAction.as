if(mtmphp <= 0)
{
   gotoAndStop("win");
   play();
}
else if(tmphp <= 0)
{
   gotoAndStop("die");
   play();
}
else if(_root.checkEvent("itemlist",2) && battleprin.ptmphp <= 0)
{
   gotoAndStop("die");
   play();
}
