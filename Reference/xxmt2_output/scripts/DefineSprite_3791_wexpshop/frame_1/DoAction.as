welcome = "战士，看来你还很弱。\n但我可以将你所得的经验值转化为你的实质力量！";
if(_root.wtower == "m")
{
   lvupcost = 70;
   stupcost = 20;
   lvup = 1;
   lvupaddhp = 250;
   lvupaddat = 3;
   lvupadddf = 3;
   stupat = 1;
   stupdf = 2;
}
else if(_root.wtower == "r")
{
   if(_root.wf == 11)
   {
      welcome = "我们经验之神有很多兄弟的。\n战士，需要将你的经验值转化为力量吗？";
   }
   lvupcost = 190;
   stupcost = 40;
   lvup = 3;
   lvupaddhp = 600;
   lvupaddat = 10;
   lvupadddf = 10;
   stupat = 3;
   stupdf = 5;
}
opt1 = "升" + lvup + "等级 (" + lvupcost + " exp)";
opt2 = "攻击+" + stupat + " (" + stupcost + " exp)";
opt3 = "防御+" + stupdf + " (" + stupcost + " exp)";
stop();
