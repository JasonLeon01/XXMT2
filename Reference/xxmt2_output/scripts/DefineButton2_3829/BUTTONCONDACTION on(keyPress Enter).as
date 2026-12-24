on(keyPress "<Enter>"){
   if(access_token == "")
   {
      getURL(authDialog,"_blank");
      gotoAndStop("loading");
      _root.sfx.gotoAndPlay("ok");
   }
   else
   {
      gotoAndStop("share");
      _root.sfx.gotoAndPlay("ok");
   }
}
