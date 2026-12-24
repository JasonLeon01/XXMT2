checkCollide = function(track, py, ph, ignoreTrack)
{
   if(!(py + ph < _parent.char._y - 8 || py > _parent.char._y + 8) && (track == _parent.chartrack || ignoreTrack))
   {
      return true;
   }
   return false;
};
