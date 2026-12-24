function nextAchievement()
{
   if(_root.gametype == "normal" && view_index < _root.gachieve.length + _root.nachieve.length - 1 || _root.gametype == "bonus" && view_index < _root.gachieve.length + _root.bachieve.length - 1)
   {
      view_index++;
      showAchievement();
      _root.sfx.gotoAndPlay("option");
   }
}
function prevAchievement()
{
   if(view_index > 0)
   {
      view_index--;
      showAchievement();
      _root.sfx.gotoAndPlay("option");
   }
}
function showAchievement()
{
   var _loc3_ = "g";
   var _loc2_ = view_index;
   var _loc4_ = 0;
   if(view_index >= _root.gachieve.length)
   {
      if(_root.gametype == "normal")
      {
         _loc3_ = "n";
         _loc2_ -= _root.gachieve.length;
      }
      else
      {
         _loc3_ = "b";
         _loc4_ = _root.nachieve.length;
         _loc2_ -= _root.gachieve.length;
      }
   }
   achievement_title.text = "「" + _root[_loc3_ + "achievement"][_loc2_] + "」";
   achievement_desc.text = "「" + _root[_loc3_ + "achievement_desc"][_loc2_] + "」";
   achievement_icon.gotoAndStop(view_index + 1 + _loc4_);
   current_index.text = view_index + 1;
   _root.debugTxt = _root[_loc3_ + "achieve"].charAt(_loc2_);
   if(_root[_loc3_ + "achieve"].charAt(_loc2_) == "0")
   {
      achievement_icon._alpha = 10;
      achievement_title.text = "「???」";
      achievement_title.textColor = 16777215;
      achievement_desc.textColor = 16777215;
   }
   else
   {
      achievement_title.textColor = 16776960;
      achievement_desc.textColor = 16776960;
      achievement_icon._alpha = 100;
   }
   if(view_index > 0)
   {
      prevarrow._alpha = 100;
   }
   else
   {
      prevarrow._alpha = 50;
   }
   if(_root.gametype == "normal" && view_index < _root.gachieve.length + _root.nachieve.length - 1 || _root.gametype == "bonus" && view_index < _root.gachieve.length + _root.bachieve.length - 1)
   {
      nextarrow._alpha = 100;
   }
   else
   {
      nextarrow._alpha = 50;
   }
}
var view_index = 0;
showAchievement();
if(_root.gametype == "normal")
{
   var count = 0;
   var i = 0;
   while(i < _root.gachieve.length)
   {
      if(_root.gachieve.charAt(i) == "1")
      {
         count++;
      }
      i++;
   }
   var i = 0;
   while(i < _root.nachieve.length)
   {
      if(_root.nachieve.charAt(i) == "1")
      {
         count++;
      }
      i++;
   }
   got_count.text = "(" + count + ")";
   total_achievement.text = _root.nachieve.length + _root.gachieve.length;
}
else
{
   var count = 0;
   var i = 0;
   while(i < _root.gachieve.length)
   {
      if(_root.gachieve.charAt(i) == "1")
      {
         count++;
      }
      i++;
   }
   var i = 0;
   while(i < _root.bachieve.length)
   {
      if(_root.bachieve.charAt(i) == "1")
      {
         count++;
      }
      i++;
   }
   got_count.text = "(" + count + ")";
   total_achievement.text = _root.bachieve.length + _root.gachieve.length;
}
