function updateTextColor()
{
   atkdiff = tmpatk - initatk;
   defdiff = tmpdef - initdef;
   if(tmphp <= dangeroushp)
   {
      healthText.textColor = 16724787;
   }
   else if(tmphp <= cautionhp)
   {
      healthText.textColor = 16776960;
   }
   else
   {
      healthText.textColor = 16777215;
   }
   if(atkdiff > 0)
   {
      atkText.textColor = 52479;
      atkDiffText.textColor = 52479;
      atkdiff = "+" + atkdiff;
   }
   else if(atkdiff < 0)
   {
      atkText.textColor = 16711680;
      atkDiffText.textColor = 16711680;
   }
   else
   {
      atkText.textColor = 16777215;
      atkdiff = "";
   }
   if(defdiff > 0)
   {
      defText.textColor = 52479;
      defDiffText.textColor = 52479;
      defdiff = "+" + defdiff;
   }
   else if(defdiff < 0)
   {
      defText.textColor = 16711680;
      defDiffText.textColor = 16711680;
   }
   else
   {
      defText.textColor = 16777215;
      defdiff = "";
   }
   if(tmptir >= _root.maxtired)
   {
      tiredText.textColor = 16724787;
   }
   else
   {
      tiredText.textColor = 16777215;
   }
   if(battleprin.ptmphp <= pdangeroushp)
   {
      battleprin.pHealthText.textColor = 16724787;
   }
   else if(battleprin.ptmphp <= pcautionhp)
   {
      battleprin.pHealthText.textColor = 16776960;
   }
   else
   {
      battleprin.pHealthText.textColor = 16751052;
   }
   matkdiff = mtmpatk - minitatk;
   mdefdiff = mtmpdef - minitdef;
   if(matkdiff > 0)
   {
      mAtkText.textColor = 52479;
      mAtkDiffText.textColor = 52479;
      matkdiff = "+" + matkdiff;
   }
   else if(matkdiff < 0)
   {
      mAtkText.textColor = 16711680;
      mAtkDiffText.textColor = 16711680;
   }
   else
   {
      mAtkText.textColor = 16777215;
      matkdiff = "";
   }
   if(mdefdiff > 0)
   {
      mDefText.textColor = 52479;
      mDefDiffText.textColor = 52479;
      mdefdiff = "+" + mdefdiff;
   }
   else if(mdefdiff < 0)
   {
      mDefText.textColor = 16711680;
      mDefDiffText.textColor = 16711680;
   }
   else
   {
      mDefText.textColor = 16777215;
      mdefdiff = "";
   }
}
function checkFullKi()
{
   if(maxcharge == charge && ki == 5)
   {
      return true;
   }
   return false;
}
turn = 0;
totaldmg = 0;
useskill = 0;
useshield = 0;
tmphp = _root.machar.myhp;
tmpatk = _root.machar.myatk - _root.machar.weakatk;
tmpdef = _root.machar.mydef - _root.machar.weakdef;
tmptir = 0;
tmptimes = _root.machar.mytimes;
atktype = _root.machar.myatktype;
maxcharge = _root.machar.maxcharge;
charge = _root.machar.charge;
ki = _root.machar.ki;
var tmpi = monpic.attachMovie(grid.maptype,"pic",100);
mname = grid.myname;
mtmphp = grid.myhp;
mtmpatk = grid.myatk;
if(grid.special == "暗魔法" && mtmpatk >= tmpdef)
{
   mtmpatk = grid.myatk * 3;
}
else if(grid.special == "特殊战斗")
{
   mtmpatk = grid.myatk + tmpdef;
}
mtmptir = 0;
mcharge = 0;
if(grid.special == "硬化" && grid.mydef < tmpatk)
{
   _root.upStat("monpic","mtmpdef",0);
   mtmpdef = tmpatk;
}
else if(grid.special == "邪眼‧硬化" && grid.mydef < tmpatk)
{
   _root.upStat("monpic","mtmpdef",0);
   mtmpatk = tmpatk;
   mtmpdef = tmpatk;
}
else
{
   mtmpdef = grid.mydef;
}
mmaxcharge = grid.maxcharge;
matktype = grid.myatktype;
changeme = grid.changeme;
if(_root.checkEvent("itemlist",2))
{
   battleprin._visible = true;
   battleprin.ptmphp = _root.prinstate.myhp;
   battleprin.ptmpdef = _root.prinstate.mydef;
   if(_root.prinstate.effect == 1)
   {
      selectsword.gotoAndStop(2);
   }
   else if(_root.prinstate.effect == 2)
   {
      selectshield.gotoAndStop(2);
   }
}
else
{
   battleprin._visible = false;
}
if(_root.sheq == -1)
{
   shield._visible = false;
}
if(_root.sweq == -1)
{
   sword._visible = false;
}
cautionhp = 600;
dangeroushp = 200;
initatk = _root.machar.myatk;
initdef = _root.machar.mydef;
pcautionhp = 200;
pdangeroushp = 100;
minitatk = grid.myatk;
minitdef = grid.mydef;
atkdiff = "";
defdiff = "";
matkdiff = "";
mdefdiff = "";
updateTextColor();
