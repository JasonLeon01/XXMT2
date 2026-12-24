i = 0;
while(i < 11)
{
   j = 0;
   while(j < 11)
   {
      _root.map["p" + (j + 1) + "_" + (i + 1)].removeMovieClip();
      j++;
   }
   i++;
}
gotoAndStop("back");
play();
