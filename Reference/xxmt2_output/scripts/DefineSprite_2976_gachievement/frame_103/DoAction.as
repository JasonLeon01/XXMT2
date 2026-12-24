if(_root.pending_achievement.length > 0 && _root.control == "normal")
{
   achievement_key = _root.pending_achievement.pop();
   gotoAndPlay(1);
}
else
{
   _root.showing_achievement = false;
   this.removeMovieClip();
}
