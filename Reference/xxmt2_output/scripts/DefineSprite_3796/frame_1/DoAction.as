function showPP(fb_id)
{
   var _loc2_ = this.createEmptyMovieClip("pp",1);
   var _loc3_ = new MovieClipLoader();
   _loc3_.loadClip("https://graph.facebook.com/" + fb_id + "/picture",_loc2_);
}
function showNoPP()
{
   this.attachMovie("nopp","pp",1);
}
if(_parent.fb_id != "")
{
   showPP(_parent.fb_id);
}
else
{
   showNoPP();
}
