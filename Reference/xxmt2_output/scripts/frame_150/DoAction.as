if(nowbgm != "off")
{
   if(wf == 1 && wtower == "m" && nowbgm != "bgm1")
   {
      stopAllSounds();
      bgm.gotoAndStop("bgm1");
      nowbgm = "bgm1";
   }
   else if((wf > 1 && wf <= 25 && wtower == "m" || wf > 23 && wf <= 25 && wtower == "r") && nowbgm != "bgm2")
   {
      stopAllSounds();
      bgm.gotoAndStop("bgm2");
      nowbgm = "bgm2";
   }
   else if((wf > 1 && wf <= 23 && wtower == "r" || wtower == "s") && nowbgm != "bgm3")
   {
      stopAllSounds();
      bgm.gotoAndStop("bgm3");
      nowbgm = "bgm3";
   }
   else if(wtower == "x" && nowbgm != "bgm_hidden")
   {
      stopAllSounds();
      bgm.gotoAndStop("bgm_hidden");
      nowbgm = "bgm_hidden";
   }
   else if(wtower == "p" && nowbgm != "bgm_palace")
   {
      stopAllSounds();
      bgm.gotoAndStop("bgm_palace");
      nowbgm = "bgm_palace";
   }
   else if(wtower == "o")
   {
      stopAllSounds();
      bgm.gotoAndStop("no");
      nowbgm = "";
   }
}
stop();
