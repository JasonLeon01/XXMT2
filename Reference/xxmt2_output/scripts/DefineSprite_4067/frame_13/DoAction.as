if(_root.pending_achievement.length > 0 && !_root.showing_achievement && _root.control == "normal")
{
   _root.showAchievement(_root.pending_achievement.pop());
}
if(_root.key.slimesilver + _root.key.slimegold + _root.key.bigslimesilver + _root.key.bigslimegold > 90)
{
   _root.getAchievement("gachieve",1);
}
if(_root.machar.myhp > 5000)
{
   _root.getAchievement("gachieve",3);
}
if(_root.gametype == "normal")
{
   if(_root.key.money > 1000)
   {
      _root.getAchievement("nachieve",38);
   }
   if(_root.manevent.indexOf("1") == -1)
   {
      _root.getAchievement("nachieve",11);
   }
   if(_root.machar.myatk > 100 && _root.machar.mydef > 100)
   {
      _root.getAchievement("nachieve",25);
   }
   if(_root.machar.myatk > 1700)
   {
      _root.getAchievement("nachieve",2);
   }
   if(_root.machar.mydef > 1700)
   {
      _root.getAchievement("nachieve",3);
   }
   if(_root.machar.myhp > 12000)
   {
      _root.getAchievement("nachieve",9);
   }
   if(_root.machar.mylv >= 140)
   {
      _root.getAchievement("nachieve",12);
   }
   if(_root.machar.mysta != "正常")
   {
      _root.getAchievement("nachieve",21);
   }
}
