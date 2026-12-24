function prepareAchievement()
{
   arr = achievement_key.split("_");
   key = arr[0];
   a_index = arr[1];
   if(key == "gachieve")
   {
      a_type = "g";
   }
   else if(key == "nachieve")
   {
      a_type = "n";
   }
   else if(key == "bachieve")
   {
      a_type = "b";
   }
   a_text = _root[a_type + "achievement"][a_index];
}
prepareAchievement();
