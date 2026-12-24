swordSkills = function()
{
   var _loc2_;
   var _loc3_;
   if(_root.battle.useskill == 2 && mylv >= _root.sword[_root.sweq])
   {
      switch(_root.sweq)
      {
         case 0:
            _loc2_ = f.attachMovie("gsw1","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            _loc3_ = Math.round(mylv * 1.5);
            damage = Math.round(damage * 1.5);
            if(damage > mylv)
            {
               if(f.tmpdef > _loc3_)
               {
                  f.tmpatk += _loc3_;
                  f.tmpdef -= mylv;
               }
            }
            if(f.grid.special != undefined && (f.grid.special.indexOf("魔法") != -1 || f.grid.special.indexOf("秘术") != -1))
            {
               _root.getAchievement("nachieve",32);
            }
            break;
         case 1:
            _loc2_ = f.attachMovie("gsw2","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            damage = Math.round(damage * 1.3);
            _root.addKi(f,Math.round(f.mcharge / 2));
            f.mcharge = 0;
            break;
         case 2:
            _loc2_ = f.attachMovie("gsw3","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            damage = Math.round(damage * 0.8);
            if(damage >= _root.battle.mtmphp)
            {
               damage = _root.battle.mtmphp - 1;
            }
            _root.battle.tmphp += Math.round(damage * 0.3);
            _root.showHeal(Math.round(damage * 0.3),f.monpic._x,f.monpic._y - 10);
            break;
         case 3:
            _loc2_ = f.attachMovie("gsw4","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            damage = Math.round(damage * 1.8);
            f.mtmptir += 15;
            break;
         case 4:
            _loc2_ = f.attachMovie("gsw5","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            damage = Math.round(damage * 5);
            if(damage >= _root.battle.mtmphp)
            {
               damage = _root.battle.mtmphp - 1;
               _root.getAchievement("nachieve",32);
            }
            if(_root.battle.tmpatk > _root.battle.mtmpdef)
            {
               _root.battle.tmpatk = _root.battle.mtmpdef;
            }
      }
      f.ki -= _root.swki[_root.sweq];
      f.tmptir += _root.swtir[_root.sweq];
      f.useskill = 0;
   }
   else
   {
      f.ki -= 1;
      damage *= 2;
      _loc2_ = f.attachMovie(f.atktype,"gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
      _loc2_._x = f.monpic._x;
      _loc2_._y = f.monpic._y;
      _loc2_.gotoAndPlay("cri");
      _root.battle.tmptir += 2;
   }
};
shieldSkills = function(mdamage)
{
   defend = 1;
   initial = true;
   inuse = _root.battle.useshield > 0 && _root.battle.useshield <= 3 && _root.sheq == 3;
   var _loc2_;
   if(inuse || _root.battle.useshield != 0 && mylv >= _root.shield[_root.sheq] && f.ki >= _root.shki[_root.sheq])
   {
      switch(_root.sheq)
      {
         case 0:
            _loc2_ = f.attachMovie("gsh1","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.mypic._x;
            _loc2_._y = f.mypic._y;
            defend = 2.5;
            break;
         case 1:
            _loc2_ = f.attachMovie("gsh2","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.mypic._x;
            _loc2_._y = f.mypic._y;
            defend = 1.5;
            f.mtmptimes = -1;
            if(f.matktype == "g4")
            {
               f.changeme = "i40";
            }
            break;
         case 2:
            _loc2_ = f.attachMovie("gsh3","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.mypic._x;
            _loc2_._y = f.mypic._y;
            if(f.grid.effatk != undefined)
            {
               f.mtmpatk -= f.grid.effatk;
            }
            if(f.grid.effdef != undefined)
            {
               f.mtmpdef -= f.grid.effdef;
            }
            if(f.grid.efftired != undefined)
            {
               f.mtmptired += f.grid.efftired;
            }
            if(f.grid.effweak != undefined)
            {
               f.mtmpatk -= f.grid.effweak;
               f.mtmpdef -= f.grid.effweak;
            }
            if(f.grid.effpoison != undefined)
            {
               f.mtmphp -= 25;
            }
            if(mdamage > 0)
            {
               if(f.grid.maptype == "m19" || f.grid.maptype == "m20" || f.grid.maptype == "m58")
               {
                  _root.getAchievement("nachieve",32);
               }
               f.mtmphp -= Math.round(myatk / 10) + Math.round(mdamage / 2.6);
               if(f.mtmphp < 0)
               {
                  f.mtmphp = 0;
               }
            }
            defend = 1.3;
            break;
         case 3:
            _loc2_ = f.attachMovie("gsh4","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.mypic._x;
            _loc2_._y = f.mypic._y;
            up_amount = Math.round(mydef / 50) + _root.machar.myhp % _root.machar.mylv;
            initial = false;
            if(f.useshield == 1)
            {
               _root.downStat("mypic","tmpdef",up_amount);
            }
            break;
         case 4:
            _loc2_ = f.attachMovie("gsh5","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.mypic._x;
            _loc2_._y = f.mypic._y;
            if(mdamage > 0)
            {
               f.battleprin.ptmphp += Math.round(mdamage * 1.5);
            }
            if(f.grid.special.indexOf("魔法") != -1 || f.grid.special.indexOf("秘术") != -1)
            {
               _root.getAchievement("nachieve",32);
            }
      }
      if(initial)
      {
         f.ki -= _root.shki[_root.sheq];
         f.tmptir += _root.shtir[_root.sheq];
      }
      f.useshield--;
   }
   return defend;
};
fight = function()
{
   f = _root.battle;
   var _loc3_ = true;
   var _loc4_;
   var _loc2_;
   var _loc6_;
   var _loc5_;
   if(_root.srand(100) < f.tmptir)
   {
      _loc4_ = f.attachMovie("miss","miss" + f.getNextHighestDepth(),f.getNextHighestDepth());
      _loc4_._x = f.monpic._x;
      _loc4_._y = f.monpic._y;
      if(f.useskill != 0)
      {
         f.useskill = 0;
      }
   }
   else
   {
      if(f.grid.special == "死气")
      {
         f.tmptir += 10;
      }
      if(f.tmpatk <= f.mtmpdef)
      {
         if(f.mtmpdef - f.tmpatk > _root.criatk)
         {
            _loc2_ = f.attachMovie("gcanthit","gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            damage = 0;
         }
         else
         {
            _loc2_ = f.attachMovie(f.atktype,"gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            damage = 1;
         }
      }
      else
      {
         damage = f.tmpatk - f.mtmpdef;
         if(f.useskill != 0)
         {
            if(f.ki >= _root.swki[_root.sweq] || f.ki >= 1 && f.useskill == 1)
            {
               swordSkills();
               if(_root.sweq == 1)
               {
                  _loc3_ = false;
               }
               f.useskill = 0;
            }
            else
            {
               _loc2_ = f.attachMovie(f.atktype,"gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
               _loc2_._x = f.monpic._x;
               _loc2_._y = f.monpic._y;
               _root.addKi(f,Math.round(f.mtmpdef / f.tmpatk * 10));
            }
         }
         else
         {
            _loc2_ = f.attachMovie(f.atktype,"gfx" + f.getNextHighestDepth(),f.getNextHighestDepth());
            _loc2_._x = f.monpic._x;
            _loc2_._y = f.monpic._y;
            _root.addKi(f,Math.round(f.mtmpdef / f.tmpatk * 10));
         }
      }
      if(damage > 0 && f.grid.special == "盾大师")
      {
         _loc6_ = _root.monsterShieldSkills();
         switch(_loc6_)
         {
            case 0:
               damage = Math.round(damage / 2);
               break;
            case 1:
               f.tmptimes = -1;
               break;
            case 2:
               _loc5_ = Math.round(damage / 4);
               _root.showDmg(_loc5_,f.mypic._x - 16,f.mypic._y + 20);
               f.tmphp -= damage;
               f.totaldmg += damage;
               if(f.tmphp < 0)
               {
                  f.tmphp = 0;
                  return false;
               }
         }
      }
      _root.showDmg(damage,f.monpic._x - 16,f.monpic._y + 20);
      if(_loc3_)
      {
         _root.maddKi(f,Math.round(damage / 3));
      }
      f.mtmphp -= damage;
      f.totaldmg += damage;
      if(f.mtmphp < 0)
      {
         f.mtmphp = 0;
      }
   }
};
weakMe = function(amount)
{
   var _loc2_ = _root.battle;
   var _loc3_ = _loc2_.attachMovie("gweak","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
   _loc3_._x = _loc2_.mypic._x;
   _loc3_._y = _loc2_.mypic._y;
   if(amount > 0)
   {
      mysta = "衰弱";
      weakatk += amount;
      weakdef += amount;
      if(weakatk > myatk)
      {
         weakatk = myatk;
      }
      if(weakdef > mydef)
      {
         weakdef = mydef;
      }
   }
   else if(amount < 0)
   {
      weakatk = 0;
      weakdef = 0;
   }
   if(weakatk > 0)
   {
      weakedatk.text = "-" + weakatk;
   }
   else
   {
      weakedatk.text = "";
   }
   if(weakdef > 0)
   {
      weakeddef.text = "-" + weakdef;
   }
   else
   {
      weakeddef.text = "";
   }
};
mysta = "正常";
mylv = 1;
if(debug)
{
   myhp = 999999;
   myatk = 1800;
   mydef = 1800;
}
else if(_root.gametype == "bonus")
{
   myhp = 5000;
   myatk = 10;
   mydef = 10;
}
else
{
   myhp = 900;
   myatk = 10;
   mydef = 10;
}
myexp = 0;
mytimes = 1;
myatktype = "g3";
maxcharge = 40;
charge = 0;
ki = 0;
weakatk = 0;
weakdef = 0;
