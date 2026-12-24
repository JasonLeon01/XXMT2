var msgcode = _root.tmsg;
curr = 0;
showwho = function()
{
   this._x = 256;
   nowtalking = msgcode.msg[curr].charAt(0);
   if(nowtalking == 0 || nowtalking == 1)
   {
      this._y = 224;
   }
   else
   {
      this._y = 64;
   }
   who = msgcode.name[nowtalking];
   pic.attachMovie(msgcode.id[nowtalking],"pic",100);
   msg = msgcode.msg[curr].substr(1,msgcode.msg[curr].length - 1);
};
showwho();
