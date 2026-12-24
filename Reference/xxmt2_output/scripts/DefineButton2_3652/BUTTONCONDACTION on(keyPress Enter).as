on(keyPress "<Enter>"){
   pic.pic.removeMovieClip();
   var parseMsg = function()
   {
      curr++;
      var _loc4_;
      var _loc3_;
      var _loc5_;
      var _loc6_;
      if(curr < msgcode.msg.length)
      {
         _loc4_ = msgcode.msg[curr].charAt(0);
         if(_loc4_ == "9")
         {
            _root.showMsgBox(msgcode.msg[curr].slice(1));
            this.removeMovieClip();
         }
         else if(_loc4_ == "8")
         {
            _loc3_ = msgcode.msg[curr].slice(1).split("-");
            _loc5_ = _loc3_[0];
            _loc6_ = _loc3_.slice(1);
            _root[_loc5_].apply(null,_loc6_);
            parseMsg();
         }
         else
         {
            showwho();
         }
      }
      else
      {
         _root.control = "normal";
         this.removeMovieClip();
      }
   };
   parseMsg();
}
