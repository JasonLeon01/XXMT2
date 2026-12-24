on(keyPress "<Enter>"){
   if(_root.savemetoken != "")
   {
      welcome = "去提一提你的朋友吧";
      _root.sfx.gotoAndPlay("cancel");
      getURL(sendDialog + "&link=" + _root.URLencode("http://www.maaak.net/mt_helpme.php?token=" + _root.savemetoken),"_blank");
   }
   else if(_root.savemetimes == 0)
   {
      welcome = "你已经使用了所有救助机会！";
      _root.sfx.gotoAndPlay("error");
   }
   else if(access_token == "")
   {
      getURL(authDialog,"_blank");
      gotoAndStop("loading");
   }
   else
   {
      gotoAndStop("share");
   }
}
