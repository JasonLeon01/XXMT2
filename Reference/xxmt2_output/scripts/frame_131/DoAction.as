if(!is_initial)
{
   is_initial = true;
   moveme = function(posx, posy)
   {
      chx = currx + posx;
      chy = curry + posy;
      var _loc2_;
      if(chx <= 11 && chy <= 11 && chx >= 1 && chy >= 1)
      {
         switch(_root.map["p" + chx + "_" + chy].maptype.charAt(0))
         {
            case "f":
               movePrin();
               currx = chx;
               curry = chy;
               me._x += posx * 32;
               me._y += posy * 32;
               _root.map["p" + chx + "_" + chy].onme();
               if(_root.machar.mysta == "中毒")
               {
                  _root.machar.myhp -= 5;
                  _root.poisondmg += 5;
                  if(_root.poisondmg > 100)
                  {
                     _root.getAchievement("nachieve",34);
                  }
                  if(_root.machar.myhp <= 0)
                  {
                     _root.machar.myhp = 0;
                     stopAllSounds();
                     _root.diereason = "中毒而死";
                     _root.control = "died";
                     _loc2_ = _root.attachMovie("wgameover","over",_root.getNextHighestDepth());
                     _loc2_._x = 210;
                     _loc2_._y = 170;
                  }
               }
               break;
            case "i":
               _root.map["p" + chx + "_" + chy].useme();
               break;
            case "h":
               _root.map["p" + chx + "_" + chy].talkme();
               break;
            case "m":
               _root.showBattle(_root.map["p" + chx + "_" + chy]);
               break;
            case "d":
               _root.map["p" + chx + "_" + chy].openme();
            default:
               return;
         }
      }
   };
   creategrid = function(nname, nx, ny)
   {
      var _loc2_ = _root.map.attachMovie(nname,"p" + nx + "_" + ny,_root.map.getNextHighestDepth());
      _loc2_.idx = nx;
      _loc2_.idy = ny;
      _loc2_._x = 16 + (nx - 1) * 32;
      _loc2_._y = 16 + (ny - 1) * 32;
      _loc2_.maptype = nname;
   };
   chgrid = function(nname, nx, ny)
   {
      nx = parseInt(nx);
      ny = parseInt(ny);
      _root.map["p" + nx + "_" + ny].removeMovieClip();
      creategrid(nname,nx,ny);
   };
   getGridCode = function(mapfloor, gridx, gridy)
   {
      var _loc5_ = 0;
      var _loc3_ = 0;
      var _loc4_ = (gridy - 1) * 11 + gridx;
      var _loc2_ = 1;
      while(_loc2_ <= _loc4_)
      {
         if(_loc2_ == _loc4_ && _loc3_ != 0)
         {
            _loc5_ = _loc3_ + 1;
         }
         _loc3_ = _root[mapfloor].indexOf("$",_loc3_ + 1);
         _loc2_ = _loc2_ + 1;
      }
      return _root[mapfloor].substring(_loc5_,_loc3_);
   };
   showMsgBox = function(msg)
   {
      _root.control = "busy";
      var _loc2_ = _root.attachMovie("msgbox","msgbox",_root.getNextHighestDepth());
      _loc2_._x = 147;
      _loc2_._y = 189;
      _loc2_.themsg = msg;
   };
   showDialog = function()
   {
      _root.control = "busy";
      _root.attachMovie("talkbox","dialog",_root.getNextHighestDepth());
   };
   showBattle = function(themon)
   {
      _root.control = "battle";
      var _loc2_ = _root.attachMovie("battlewin","battle",_root.getNextHighestDepth());
      _loc2_._x = 175;
      _loc2_._y = 100;
      battle.grid = themon;
   };
   poisonMe = function()
   {
      var _loc2_;
      var _loc3_;
      if(_root.machar.mysta == "正常")
      {
         _root.machar.mysta = "中毒";
         _loc2_ = _root.battle;
         _loc3_ = _loc2_.attachMovie("gpoison","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.mypic._x;
         _loc3_._y = _loc2_.mypic._y;
      }
   };
   monsterNormalHit = function()
   {
      damage = -1;
      var _loc2_ = _root.battle;
      var _loc5_;
      var _loc3_;
      var _loc4_;
      if(srand(100) < _loc2_.mtmptir)
      {
         _loc5_ = _loc2_.attachMovie("miss","miss" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc5_._x = _loc2_.mypic._x;
         _loc5_._y = _loc2_.mypic._y;
         if(_loc2_.mcharge == _loc2_.mmaxcharge)
         {
            _loc2_.mcharge = 0;
         }
      }
      else
      {
         if(_loc2_.mtmpatk <= _loc2_.tmpdef)
         {
            if(_loc2_.tmpdef - _loc2_.mtmpatk > cridef)
            {
               damage = 0;
            }
            else
            {
               damage = 1;
            }
         }
         else
         {
            damage = _loc2_.mtmpatk - _loc2_.tmpdef;
         }
         if(_loc2_.grid.special == "狂战士之斧")
         {
            damage += 100;
         }
         if(damage <= 0)
         {
            _loc3_ = _loc2_.attachMovie("gcanthit","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc3_._x = _loc2_.mypic._x;
            _loc3_._y = _loc2_.mypic._y;
         }
         else if(_loc2_.grid.special == "剑大师")
         {
            _loc4_ = "";
            switch(_loc2_.grid.skillTurn)
            {
               case 0:
                  _loc4_ = "gsw4";
                  break;
               case 1:
                  _loc4_ = "gsw2";
                  break;
               case 2:
                  _loc4_ = "gsw3";
            }
            _loc3_ = _loc2_.attachMovie(_loc4_,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc3_._x = _loc2_.mypic._x;
            _loc3_._y = _loc2_.mypic._y;
            _loc3_._xscale = -100;
         }
         else
         {
            _loc3_ = _loc2_.attachMovie(_loc2_.matktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc3_._x = _loc2_.mypic._x;
            _loc3_._y = _loc2_.mypic._y;
         }
         if(_loc2_.mcharge == _loc2_.mmaxcharge && damage > 0 && _loc2_.grid.special != "剑大师" && _loc2_.grid.special != "盾大师")
         {
            _loc3_.gotoAndPlay("cri");
            if(_loc2_.grid.special.indexOf("必杀") >= 0 && _loc2_.grid.special != undefined)
            {
               damage = Math.round(damage * 2.5);
            }
            else if(_loc2_.grid.special == "天地破坏剑")
            {
               damage *= 4;
            }
            else
            {
               damage *= 2;
            }
            _loc2_.mcharge = 0;
            _loc2_.mtmptir = _loc2_.mtmptir + 1;
         }
         else
         {
            maddKi(_loc2_,Math.round(_loc2_.tmpdef / _loc2_.mtmpatk * 10));
         }
         if(_loc2_.grid.special == "超负荷魔力")
         {
            _loc3_.damage = damage;
         }
         divid = _root.machar.shieldSkills(damage);
         damage = Math.ceil(damage / divid);
         _root.showDmg(damage,_loc2_.mypic._x - 16,_loc2_.mypic._y + 20);
         _loc2_.tmphp -= damage;
         _root.addKi(_loc2_,Math.round(damage / 10));
         _loc2_.totaldmg += damage;
         if(_loc2_.tmphp < 0)
         {
            _loc2_.tmphp = 0;
         }
      }
      return damage;
   };
   monsterMagicHit = function()
   {
      damage = -1;
      var _loc2_ = _root.battle;
      var _loc4_;
      var _loc3_;
      if(srand(100) < _loc2_.mtmptir)
      {
         _loc4_ = _loc2_.attachMovie("miss","miss" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc4_._x = _loc2_.mypic._x;
         _loc4_._y = _loc2_.mypic._y;
         if(_loc2_.mcharge == _loc2_.mmaxcharge)
         {
            _loc2_.mcharge = 0;
         }
      }
      else
      {
         damage = _loc2_.mtmpatk;
         _loc3_ = _loc2_.attachMovie(_loc2_.matktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.mypic._x;
         _loc3_._y = _loc2_.mypic._y;
         if(_loc2_.mcharge == _loc2_.mmaxcharge)
         {
            _loc3_.gotoAndPlay("cri");
            damage *= 2;
            _loc2_.mcharge = 0;
            _loc2_.mtmptir = _loc2_.mtmptir + 1;
         }
         else
         {
            maddKi(_loc2_,Math.round(_loc2_.tmpdef / _loc2_.mtmpatk * 10));
         }
         divid = _root.machar.shieldSkills(damage);
         damage = Math.ceil(damage / divid);
         _root.showDmg(damage,_loc2_.mypic._x - 16,_loc2_.mypic._y + 20);
         _loc2_.tmphp -= damage;
         if(_loc2_.grid.special != "暗魔法")
         {
            _root.addKi(_loc2_,Math.round(damage / 10));
         }
         _loc2_.totaldmg += damage;
         if(_loc2_.tmphp < 0)
         {
            _loc2_.tmphp = 0;
         }
      }
      return damage;
   };
   monsterSpecialHit = function()
   {
      damage = -1;
      var _loc2_ = _root.battle;
      var _loc5_;
      var _loc3_;
      var _loc4_;
      if(srand(100) < _loc2_.mtmptir)
      {
         _loc5_ = _loc2_.attachMovie("miss","miss" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc5_._x = _loc2_.battleprin._x;
         _loc5_._y = _loc2_.battleprin._y;
         if(_loc2_.mcharge == _loc2_.mmaxcharge)
         {
            _loc2_.mcharge = 0;
         }
      }
      else
      {
         damage = _loc2_.mtmpatk;
         _loc3_ = _loc2_.attachMovie(_loc2_.matktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.battleprin._x;
         _loc3_._y = _loc2_.battleprin._y;
         if(_loc2_.mcharge == _loc2_.mmaxcharge)
         {
            _loc3_.gotoAndPlay("cri");
            if(_loc2_.grid.special == "魔法剑")
            {
               damage *= 3;
            }
            else
            {
               damage *= 2;
            }
            _loc2_.mcharge = 0;
            _loc2_.mtmptir = _loc2_.mtmptir + 1;
         }
         else
         {
            maddKi(_loc2_,Math.round(_loc2_.battleprin.ptmpdef / _loc2_.mtmpatk * 10));
         }
         _root.showDmg(damage,_loc2_.battleprin._x - 45,_loc2_.battleprin._y - 25);
         _loc2_.battleprin.ptmphp -= damage;
         _loc2_.totaldmg += damage;
         if(_root.prinstate.effect == 1)
         {
            _loc4_ = _loc2_.attachMovie("gprin1","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc4_._x = _loc2_.battleprin._x;
            _loc4_._y = _loc2_.battleprin._y;
            _loc2_.mtmphp -= Math.round(damage / 2);
            if(_loc2_.mtmphp < 0)
            {
               _loc2_.mtmphp = 0;
            }
         }
         else if(_root.prinstate.effect == 2)
         {
            _loc4_ = _loc2_.attachMovie("gprin3","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc4_._x = _loc2_.battleprin._x;
            _loc4_._y = _loc2_.battleprin._y;
            _loc2_.mtmptir += 5;
         }
         else if(_root.prinstate.effect == 3)
         {
            _loc4_ = _loc2_.attachMovie("gprin2","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc4_._x = _loc2_.battleprin._x;
            _loc4_._y = _loc2_.battleprin._y;
            _root.addKi(_loc2_,Math.round(damage / 3));
         }
         if(_loc2_.battleprin.ptmphp < 0)
         {
            _loc2_.battleprin.ptmphp = 0;
         }
      }
      return damage;
   };
   monsterSpecialMagic = function(is_critical)
   {
      if(is_critical == undefined)
      {
         is_critical = false;
      }
      damage = -1;
      var _loc2_ = _root.battle;
      var _loc5_;
      var _loc3_;
      var _loc4_;
      if(srand(100) < _loc2_.mtmptir)
      {
         _loc5_ = _loc2_.attachMovie("miss","miss" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc5_._x = _loc2_.battleprin._x;
         _loc5_._y = _loc2_.battleprin._y;
      }
      else
      {
         if(_loc2_.mtmpatk <= _loc2_.battleprin.ptmpdef)
         {
            damage = 1;
         }
         else
         {
            damage = _loc2_.mtmpatk - _loc2_.battleprin.ptmpdef;
         }
         _loc3_ = _loc2_.attachMovie(_loc2_.matktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_.battleprin._x;
         _loc3_._y = _loc2_.battleprin._y;
         if(is_critical)
         {
            _loc3_.gotoAndPlay("cri");
            damage *= 2;
            _loc2_.mtmptir = _loc2_.mtmptir + 1;
         }
         else
         {
            maddKi(_loc2_,Math.round(_loc2_.battleprin.ptmpdef / _loc2_.mtmpatk * 10));
         }
         _root.showDmg(damage,_loc2_.battleprin._x - 45,_loc2_.battleprin._y - 25);
         _loc2_.battleprin.ptmphp -= damage;
         _loc2_.totaldmg += damage;
         if(_root.prinstate.effect == 1)
         {
            _loc4_ = _loc2_.attachMovie("gprin1","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc4_._x = _loc2_.battleprin._x;
            _loc4_._y = _loc2_.battleprin._y;
            _loc2_.mtmphp -= Math.round(damage / 2);
            if(_loc2_.mtmphp < 0)
            {
               _loc2_.mtmphp = 0;
            }
         }
         else if(_root.prinstate.effect == 2)
         {
            _loc4_ = _loc2_.attachMovie("gprin3","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc4_._x = _loc2_.battleprin._x;
            _loc4_._y = _loc2_.battleprin._y;
            _loc2_.mtmptir += 5;
         }
         else if(_root.prinstate.effect == 3)
         {
            _loc4_ = _loc2_.attachMovie("gprin2","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
            _loc4_._x = _loc2_.battleprin._x;
            _loc4_._y = _loc2_.battleprin._y;
            _root.addKi(_loc2_,Math.round(damage / 3));
         }
         if(_loc2_.battleprin.ptmphp < 0)
         {
            _loc2_.battleprin.ptmphp = 0;
         }
      }
      return damage;
   };
   monsterSuperMagic = function()
   {
      var _loc3_ = _root.battle;
      var _loc2_ = -1;
      if(_loc3_.mcharge != _loc3_.mmaxcharge)
      {
         _loc2_ = monsterMagicHit();
         _loc2_ += monsterSpecialMagic();
      }
      else
      {
         _loc2_ = monsterMagicHit();
         _loc2_ += monsterSpecialMagic(true);
      }
      return _loc2_;
   };
   selfHit = function()
   {
      var _loc2_ = _root.battle;
      var _loc4_;
      var _loc3_;
      if(_root.srand(100) < _loc2_.tmptir)
      {
         _loc4_ = _loc2_.attachMovie("miss","miss" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc4_._x = _loc2_.mypic._x;
         _loc4_._y = _loc2_.mypic._y;
         if(_loc2_.useskill != 0)
         {
            _loc2_.useskill = 0;
         }
      }
      else
      {
         if(_root.srand(100) < 40 && _loc2_.ki >= _root.swki[_root.sweq] && _loc2_.useskill == 0 && _loc2_.tmptir < _root.maxtired)
         {
            _loc2_.useskill = 2;
         }
         if(_loc2_.tmpatk <= _loc2_.tmpdef)
         {
            if(_loc2_.tmpdef - _loc2_.tmpatk > _root.criatk)
            {
               _loc3_ = _loc2_.attachMovie("gcanthit","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc3_._x = _loc2_.mypic._x;
               _loc3_._y = _loc2_.mypic._y;
               damage = 0;
            }
            else
            {
               _loc3_ = _loc2_.attachMovie(_loc2_.atktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc3_._x = _loc2_.mypic._x;
               _loc3_._y = _loc2_.mypic._y;
               damage = 1;
            }
         }
         else
         {
            damage = _loc2_.tmpatk - _loc2_.tmpdef;
            if(_loc2_.useskill != 0)
            {
               if(_loc2_.ki >= _root.swki[_root.sweq])
               {
                  damage = _root.selfSwordSkills(damage);
                  _loc2_.useskill = 0;
               }
               else
               {
                  _loc3_ = _loc2_.attachMovie(_loc2_.atktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
                  _loc3_._x = _loc2_.mypic._x;
                  _loc3_._y = _loc2_.mypic._y;
                  _root.addKi(_loc2_,Math.round(_loc2_.tmpdef / _loc2_.tmpatk * 10));
               }
            }
            else
            {
               _loc3_ = _loc2_.attachMovie(_loc2_.atktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc3_._x = _loc2_.mypic._x;
               _loc3_._y = _loc2_.mypic._y;
               _root.addKi(_loc2_,Math.round(_loc2_.tmpdef / _loc2_.tmpatk * 10));
            }
         }
         divid = _root.selfShieldSkills(damage);
         damage = Math.ceil(damage / divid);
         _root.showDmg(damage,_loc2_.mypic._x - 16,_loc2_.mypic._y + 20);
         _loc2_.tmphp -= damage;
         _loc2_.totaldmg += damage;
         if(_loc2_.tmphp < 0)
         {
            _loc2_.tmphp = 0;
         }
      }
   };
   selfSwordSkills = function(damage)
   {
      var _loc2_ = _root.battle;
      var _loc4_;
      var _loc5_;
      if(_root.battle.useskill == 2 && _root.machar.mylv >= _root.sword[_root.sweq])
      {
         switch(_root.sweq)
         {
            case 0:
               _loc4_ = _loc2_.attachMovie("gsw1","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc4_._x = _loc2_.mypic._x;
               _loc4_._y = _loc2_.mypic._y;
               _loc5_ = Math.round(_root.machar.mylv * 1.5);
               damage = Math.round(damage * 1.8);
               if(damage > _root.machar.mylv)
               {
                  if(_loc2_.tmpdef > _loc5_)
                  {
                     _loc2_.tmpatk += _loc5_;
                     _loc2_.tmpdef -= _root.machar.mylv;
                  }
               }
               break;
            case 1:
               _loc4_ = _loc2_.attachMovie("gsw2","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc4_._x = _loc2_.mypic._x;
               _loc4_._y = _loc2_.mypic._y;
               _loc2_.charge = 0;
               break;
            case 2:
               _loc4_ = _loc2_.attachMovie("gsw3","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc4_._x = _loc2_.mypic._x;
               _loc4_._y = _loc2_.mypic._y;
               damage = 100;
               break;
            case 3:
               _loc4_ = _loc2_.attachMovie("gsw4","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc4_._x = _loc2_.mypic._x;
               _loc4_._y = _loc2_.mypic._y;
               damage = Math.round(damage * 1.5);
               _loc2_.tmptir += 15;
               break;
            case 4:
               _loc4_ = _loc2_.attachMovie("gsw5","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc4_._x = _loc2_.mypic._x;
               _loc4_._y = _loc2_.mypic._y;
               damage = Math.round(damage * 5);
               if(damage >= _root.battle.tmphp)
               {
                  damage = _root.battle.tmphp - 1;
               }
               if(_root.battle.tmpatk > _root.battle.tmpdef)
               {
                  _root.battle.tmpatk = _root.battle.tmpdef;
               }
         }
         _loc2_.ki -= _root.swki[_root.sweq];
         _loc2_.tmptir += _root.swtir[_root.sweq];
         _loc2_.useskill = 0;
      }
      else
      {
         _loc2_.ki -= 1;
         damage *= 2;
         _loc4_ = _loc2_.attachMovie(_loc2_.atktype,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc4_._x = _loc2_.mypic._x;
         _loc4_._y = _loc2_.mypic._y;
         _loc4_.gotoAndPlay("cri");
         _root.battle.tmptir += 2;
      }
      return damage;
   };
   monsterShieldSkills = function()
   {
      var _loc2_ = _root.battle;
      var _loc5_ = _loc2_.grid.skillTurn;
      var _loc3_ = "";
      switch(_loc5_)
      {
         case 0:
            _loc3_ = "gsh1";
            break;
         case 1:
            _loc3_ = "gsh2";
            break;
         case 2:
            _loc3_ = "gsh3";
      }
      var _loc4_ = _loc2_.attachMovie(_loc3_,"gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
      _loc4_._x = _loc2_.monpic._x;
      _loc4_._y = _loc2_.monpic._y;
      _loc4_._xscale = -100;
      _loc2_.grid.skillTurn = (_loc2_.grid.skillTurn + 1) % 3;
      return _loc5_;
   };
   selfShieldSkills = function(mdamage)
   {
      var _loc2_ = _root.battle;
      var _loc3_ = 1;
      var _loc4_ = true;
      var _loc7_ = _root.battle.useshield > 0 && _root.battle.useshield <= 3 && _root.sheq == 3;
      var _loc5_;
      if(_loc7_ || _root.battle.useshield != 0 && _root.machar.mylv >= _root.shield[_root.sheq] && _loc2_.ki >= _root.shki[_root.sheq])
      {
         switch(_root.sheq)
         {
            case 0:
               _loc5_ = _loc2_.attachMovie("gsh1","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc5_._x = _loc2_.mypic._x;
               _loc5_._y = _loc2_.mypic._y;
               _loc3_ = 2.5;
               break;
            case 1:
               _loc5_ = _loc2_.attachMovie("gsh2","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc5_._x = _loc2_.mypic._x;
               _loc5_._y = _loc2_.mypic._y;
               _loc3_ = 1.5;
               break;
            case 2:
               _loc5_ = _loc2_.attachMovie("gsh3","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc5_._x = _loc2_.mypic._x;
               _loc5_._y = _loc2_.mypic._y;
               if(mdamage > 0)
               {
                  _loc2_.tmphp -= Math.round(mdamage / 2.6);
                  if(_loc2_.tmphp < 0)
                  {
                     _loc2_.tmphp = 0;
                  }
               }
               _loc3_ = 1.3;
               break;
            case 3:
               _loc5_ = _loc2_.attachMovie("gsh4","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc5_._x = _loc2_.mypic._x;
               _loc5_._y = _loc2_.mypic._y;
               up_amount = (_root.machar.myexp + _root.machar.mydef) % _root.machar.mylv;
               _loc4_ = false;
               if(_loc2_.useshield == 1)
               {
                  _loc2_.tmpdef -= up_amount;
               }
               break;
            case 4:
               _loc5_ = _loc2_.attachMovie("gsh5","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
               _loc5_._x = _loc2_.mypic._x;
               _loc5_._y = _loc2_.mypic._y;
               if(mdamage > 0)
               {
                  _loc2_.battleprin.ptmphp += Math.round(mdamage * 1.5);
               }
         }
         if(_loc4_)
         {
            _loc2_.ki -= _root.shki[_root.sheq];
            _loc2_.tmptir += _root.shtir[_root.sheq];
         }
         _loc2_.useshield = _loc2_.useshield - 1;
      }
      return _loc3_;
   };
   showDmg = function(dmg, px, py)
   {
      var _loc2_ = _root.battle.attachMovie("damagetxt","dmg" + _root.battle.getNextHighestDepth(),_root.battle.getNextHighestDepth());
      _loc2_.dmg = "" + dmg;
      _loc2_._x = px;
      _loc2_._y = py;
   };
   showHeal = function(dmg, px, py)
   {
      var _loc2_ = _root.battle.attachMovie("healtxt","dmg" + _root.battle.getNextHighestDepth(),_root.battle.getNextHighestDepth());
      _loc2_.dmg = "+" + dmg;
      _loc2_._x = px;
      _loc2_._y = py;
   };
   triggerEvent = function(wtevent, index)
   {
      if(_root[wtevent].charAt(index) == "1")
      {
         _root[wtevent] = _root[wtevent].substr(0,index) + "0" + _root[wtevent].substr(index + 1,length(_root[wtevent]) - (index + 1));
         return true;
      }
      return false;
   };
   enableEvent = function(wtevent, index)
   {
      if(_root[wtevent].charAt(index) == "0")
      {
         _root[wtevent] = _root[wtevent].substr(0,index) + "1" + _root[wtevent].substr(index + 1,length(_root[wtevent]) - (index + 1));
         return true;
      }
      return false;
   };
   checkEvent = function(wtevent, index)
   {
      if(_root[wtevent].charAt(index) == "1")
      {
         return true;
      }
      return false;
   };
   getDetail = function()
   {
      monsdetail = new Array();
      i = 0;
      var _loc2_;
      while(i < 11)
      {
         j = 0;
         while(j < 11)
         {
            _loc2_ = _root.map["p" + (j + 1) + "_" + (i + 1)];
            if(_loc2_.maptype.charAt(0) == "m")
            {
               tmp = false;
               k = 0;
               while(k < monsdetail.length)
               {
                  if(_loc2_.maptype == monsdetail[k].maptype)
                  {
                     tmp = true;
                  }
                  k++;
               }
               if(tmp == false)
               {
                  monsdetail.push(_loc2_);
               }
            }
            j++;
         }
         i++;
      }
   };
   nextOption = function(obj)
   {
      if(obj._currentframe < obj._totalframes)
      {
         _root.sfx.gotoAndPlay("option");
         obj.nextFrame();
      }
   };
   prevOption = function(obj)
   {
      if(obj._currentframe > 1)
      {
         _root.sfx.gotoAndPlay("option");
         obj.prevFrame();
      }
   };
   movePrin = function()
   {
      if(_root.checkEvent("itemlist",2))
      {
         if(prinx <= currx && priny == curry)
         {
            prin.gotoAndPlay("r");
         }
         else if(prinx > currx && priny == curry)
         {
            prin.gotoAndPlay("l");
         }
         else if(prinx == currx && priny <= curry)
         {
            prin.gotoAndPlay("f");
         }
         else if(prinx == currx && priny > curry)
         {
            prin.gotoAndPlay("b");
         }
         prin._x = me._x;
         prin._y = me._y;
         prinx = currx;
         priny = curry;
      }
   };
   ending = function()
   {
      recordGame(1);
      _root.gotoAndStop("ending");
   };
   exittower = function()
   {
      _root.enterBonusHP = _root.machar.myhp;
      _root.dir = "t";
      _root.sfx.gotoAndPlay("fall");
      _root.control = "busy";
      _root.gotoAndPlay("go");
   };
   enableprineffect = function(which)
   {
      _root.prinstate.effect = parseInt(which);
   };
   srand = function(numb)
   {
      var _loc2_ = _root.battle;
      myseed = _loc2_.turn + _loc2_.totaldmg + _loc2_.tmphp * 3 + _loc2_.tmpatk + _loc2_.tmpdef + _loc2_.charge * 3 + _loc2_.maxcharge + _loc2_.ki + _loc2_.tmptimes + _loc2_.mtmphp * 3 + _loc2_.mtmpatk + _loc2_.mtmpdef + _loc2_.mcharge * 3 + _loc2_.mmaxcharge + machar.myexp + key.money + addseed + seedtimes + kocount;
      seedtimes += 1;
      seedtimes %= 1000;
      whichseed = myseed % seed.length;
      theindex = myseed % 100;
      return seed[whichseed][theindex] % numb;
   };
   getToken = function(part)
   {
      var _loc2_ = new Date();
      to = "";
      var _loc1_ = 0;
      while(_loc1_ < part)
      {
         to += chr(random(26) + 65 + (random(2) != 0 ? 32 : 0)) + chr(random(26) + 65 + (random(2) != 0 ? 32 : 0)) + chr(random(26) + 65 + (random(2) != 0 ? 32 : 0)) + chr(random(26) + 65 + (random(2) != 0 ? 32 : 0));
         _loc1_ = _loc1_ + 1;
      }
      to += "-" + _loc2_.getFullYear() + "" + (_loc2_.getMonth() + 1) + "" + _loc2_.getDate() + "-" + _loc2_.getDay() + "" + _loc2_.getSeconds();
      return to;
   };
   maddKi = function(targ, addvalue)
   {
      if(targ.mmaxcharge > targ.mcharge + addvalue)
      {
         targ.mcharge += addvalue;
      }
      else
      {
         targ.mcharge = targ.mmaxcharge;
      }
   };
   addKi = function(targ, addvalue)
   {
      if(_root.battle.grid.special == "死寂光环")
      {
         return undefined;
      }
      targ.charge += addvalue;
      while(targ.maxcharge < targ.charge)
      {
         if(targ.ki < 5)
         {
            targ.ki = targ.ki + 1;
            targ.charge -= targ.maxcharge;
         }
         else
         {
            targ.charge = targ.maxcharge;
         }
      }
   };
   subKi = function(targ, subvalue)
   {
      while(targ.charge < subvalue)
      {
         if(targ.ki <= 0)
         {
            targ.charge = 0;
            return undefined;
         }
         targ.ki = targ.ki - 1;
         subvalue -= targ.charge;
         targ.charge = targ.maxcharge;
      }
      targ.charge -= subvalue;
   };
   updateKi = function()
   {
      _root.machar.ki = _root.battle.ki;
      _root.machar.charge = _root.battle.charge;
   };
   downStat = function(target, stat, amount)
   {
      var _loc2_ = _root.battle;
      var _loc3_;
      if(target != "")
      {
         _loc3_ = _loc2_.attachMovie("gweak","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_[target]._x;
         _loc3_._y = _loc2_[target]._y;
      }
      if(_loc2_[stat] > amount)
      {
         _loc2_[stat] -= amount;
      }
      else
      {
         _loc2_[stat] = 0;
      }
   };
   upStat = function(target, stat, amount)
   {
      var _loc2_ = _root.battle;
      var _loc3_;
      if(target != "")
      {
         _loc3_ = _loc2_.attachMovie("gupstat","gfx" + _loc2_.getNextHighestDepth(),_loc2_.getNextHighestDepth());
         _loc3_._x = _loc2_[target]._x;
         _loc3_._y = _loc2_[target]._y;
      }
      _loc2_[stat] += amount;
   };
   URLencode = function(url)
   {
      var _loc2_ = new Array(":","/","?","=","&"," ");
      var _loc4_ = new Array("%3A","%2F","%3F","%3D","%26","%20");
      var _loc1_ = 0;
      while(_loc1_ < _loc2_.length)
      {
         url = url.split(_loc2_[_loc1_]).join(_loc4_[_loc1_]);
         _loc1_ = _loc1_ + 1;
      }
      return url;
   };
   recordGame = function(gameClear)
   {
      _root.record = new LoadVars();
      _root.record.game_clear = gameClear;
      _root.record.die_reason = _root.diereason;
      _root.record.game_type = _root.gametype;
      var _loc4_ = new Array("weakdef","weakatk","mysta","mylv","myhp","myatk","mydef","maxcharge","myexp");
      i = 0;
      while(i < _loc4_.length)
      {
         _root.record["char_" + _loc4_[i]] = _root.machar[_loc4_[i]];
         i++;
      }
      var _loc3_ = new Array("slimesilver","bigslimesilver","slimegold","bigslimegold","ykey","bkey","rkey","money","wwater","swater");
      i = 0;
      while(i < _loc3_.length)
      {
         _root.record["item_" + _loc3_[i]] = _root.key[_loc3_[i]];
         i++;
      }
      var _loc5_ = new Array("nachieve","bachieve","gachieve","savemetimes","deepestbonus","balleffect","kocount","regen_amount","itemlist","maxtired","bonus","inrank","criatk","cridef","keynum","mapevent","manevent","playtime","sweq","sheq","token");
      i = 0;
      while(i < _loc5_.length)
      {
         _root.record["root_" + _loc5_[i]] = _root[_loc5_[i]];
         i++;
      }
      var _loc2_ = new Array("myhp","mydef","effect");
      i = 0;
      while(i < _loc2_.length)
      {
         if(_root.checkEvent("itemlist",2))
         {
            _root.record["prin_" + _loc2_[i]] = _root.prinstate[_loc2_[i]];
         }
         else
         {
            _root.record["prin_" + _loc2_[i]] = 0;
         }
         i++;
      }
      i = 0;
      while(i < 5)
      {
         _root.record["sword_" + i] = _root.sword[i];
         _root.record["shield_" + i] = _root.shield[i];
         i++;
      }
   };
   decodeResult = function(resp)
   {
      var _loc4_ = new Object();
      var _loc3_ = resp.split(";");
      var _loc1_ = 0;
      var _loc2_;
      while(_loc1_ < _loc3_.length)
      {
         _loc2_ = _loc3_[_loc1_].split(":");
         _loc4_[_loc2_[0]] = _loc2_[1];
         _loc1_ = _loc1_ + 1;
      }
      return _loc4_;
   };
   prepareShareInfo = function(msg, link, linkname, description, picture)
   {
      fbShareInfo = new Object();
      fbShareInfo.msg = msg;
      fbShareInfo.link = link;
      fbShareInfo.linkname = linkname;
      fbShareInfo.description = description;
      fbShareInfo.picture = "http://www.maaak.net" + picture + "?" + random(10000);
   };
   generateBonusMap = function(atleast)
   {
      var _loc7_;
      var _loc6_;
      var _loc9_;
      var _loc3_;
      var _loc2_;
      var _loc8_;
      var _loc4_;
      var _loc1_;
      var _loc5_;
      do
      {
         resetBonusMap();
         _loc7_ = random(11);
         _loc6_ = random(11);
         _loc9_ = new Object();
         _loc9_.tx = _loc7_;
         _loc9_.ty = _loc6_;
         _loc3_ = _loc7_;
         _loc2_ = _loc6_;
         _loc8_ = 40;
         _loc4_ = 0;
         setGrid(_loc3_,_loc2_,"f");
         _loc4_ = _loc8_;
         while(_loc4_ > 0)
         {
            _loc1_ = getAvailables(_loc3_,_loc2_);
            if(_loc1_.length == 0)
            {
               break;
            }
            _loc5_ = random(_loc1_.length);
            _loc3_ = _loc1_[_loc5_].tx;
            _loc2_ = _loc1_[_loc5_].ty;
            setGrid(_loc3_,_loc2_,"f");
            _loc4_ = _loc4_ - 1;
         }
         setGrid(_loc7_,_loc6_,"s");
         setGrid(_loc3_,_loc2_,"e");
      }
      while(_loc8_ - _loc4_ <= atleast + 3);
      return _loc9_;
   };
   formatBonusMap = function(monsterCount, itemCount, maxFloor)
   {
      var _loc2_ = new Array();
      var _loc4_;
      i = 0;
      while(i < 11)
      {
         j = 0;
         while(j < 11)
         {
            if(grid(j,i) == "f")
            {
               _loc4_ = new Object();
               _loc4_.tx = j;
               _loc4_.ty = i;
               _loc2_.push(_loc4_);
            }
            j++;
         }
         i++;
      }
      var _loc7_ = 30 - Math.round(15 * _root.wf / maxFloor);
      var _loc10_ = 10 + Math.round(35 * _root.wf / maxFloor);
      var _loc13_ = 5 + Math.round(25 * _root.wf / maxFloor);
      var _loc11_ = _root.wf <= 5 ? 0 : 5 + Math.round(45 * _root.wf / maxFloor);
      var _loc8_ = 30 - Math.round(5 * _root.wf / maxFloor);
      var _loc9_ = 20 + Math.round(25 * _root.wf / maxFloor);
      var _loc12_ = 5 + Math.round(10 * _root.wf / maxFloor);
      i = 0;
      var _loc6_;
      var _loc3_;
      var _loc5_;
      while(i < monsterCount)
      {
         _loc6_ = random(_loc2_.length);
         _loc3_ = "m";
         _loc5_ = random(100);
         if(_loc5_ < _loc7_)
         {
            _loc3_ = "M";
         }
         else if(_loc5_ < _loc7_ + _loc10_)
         {
            _loc3_ = "g";
         }
         else if(_loc5_ < _loc7_ + _loc10_ + _loc13_)
         {
            _loc3_ = "G";
         }
         if(gametype == "bonus" && random(100) < _loc11_)
         {
            if(_loc5_ < _loc8_)
            {
               _loc3_ = "Y";
            }
            else if(_loc5_ < _loc9_ + _loc8_)
            {
               _loc3_ = "x";
            }
            else if(_loc5_ < _loc9_ + _loc8_ + _loc12_)
            {
               _loc3_ = "X";
            }
            else
            {
               _loc3_ = "y";
            }
         }
         setGrid(_loc2_[_loc6_].tx,_loc2_[_loc6_].ty,_loc3_);
         _loc2_.splice(_loc6_,1);
         i++;
      }
      i = 0;
      while(i < itemCount)
      {
         _loc6_ = random(_loc2_.length);
         setGrid(_loc2_[_loc6_].tx,_loc2_[_loc6_].ty,"i");
         _loc2_.splice(_loc6_,1);
         i++;
      }
   };
   resetBonusMap = function()
   {
      bonusMap = new Array(121);
      i = 0;
      while(i < 11)
      {
         j = 0;
         while(j < 11)
         {
            setGrid(j,i,"w");
            j++;
         }
         i++;
      }
   };
   convertGridcode = function(mapCode, wallmode)
   {
      switch(mapCode)
      {
         case "f":
            return "f3";
         case "w":
            if(wallmode == 0)
            {
               return "w45";
            }
            if(wallmode == 1)
            {
               return "w46";
            }
            return random(2) != 1 ? "w45" : "w46";
         case "s":
            return "f37";
         case "e":
            return "f14";
         case "m":
            return "m36";
         case "M":
            return "m37";
         case "g":
            return "m60";
         case "G":
            return "m61";
         case "i":
            return random(4) != 1 ? "i7" : "i8";
         case "y":
            return "m86";
         case "Y":
            return "m87";
         case "x":
            return "m88";
         case "X":
            return "m89";
         default:
            return "w1";
      }
   };
   grid = function(tx, ty)
   {
      return bonusMap[ty * 11 + tx];
   };
   setGrid = function(tx, ty, v)
   {
      bonusMap[ty * 11 + tx] = v;
   };
   isAvailable = function(check_x, check_y, current_x, current_y)
   {
      if(check_x <= 0 || check_y <= 0 || check_x >= 11 || check_y >= 11 || grid(check_x,check_y) == "f")
      {
         return false;
      }
      var _loc3_ = grid(check_x - 1,check_y);
      if(!(check_x - 1 == current_x && check_y == current_y) && _loc3_ == "f")
      {
         return false;
      }
      _loc3_ = grid(check_x + 1,check_y);
      if(!(check_x + 1 == current_x && check_y == current_y) && _loc3_ == "f")
      {
         return false;
      }
      _loc3_ = grid(check_x,check_y - 1);
      if(!(check_x == current_x && check_y - 1 == current_y) && _loc3_ == "f")
      {
         return false;
      }
      _loc3_ = grid(check_x,check_y + 1);
      if(!(check_x == current_x && check_y + 1 == current_y) && _loc3_ == "f")
      {
         return false;
      }
      return true;
   };
   getAchievement = function(which, index)
   {
      index = parseInt(index);
      var _loc3_;
      if(!_root.checkEvent(which,index))
      {
         _loc3_ = which + "_" + index;
         _root.enableEvent(which,index);
         if(_root.showing_achievement || _root.control != "normal")
         {
            pending_achievement.push(_loc3_);
         }
         else
         {
            showAchievement(_loc3_);
         }
      }
   };
   showAchievement = function(key)
   {
      showing_achievement = true;
      var _loc2_ = _root.attachMovie("gachievement","gachievement",_root.getNextHighestDepth());
      _loc2_._x = 368;
      _loc2_._y = 208;
      _loc2_.achievement_key = key;
   };
   getAvailables = function(current_x, current_y)
   {
      var _loc4_ = new Array(0);
      var _loc1_;
      if(isAvailable(current_x - 1,current_y,current_x,current_y))
      {
         _loc1_ = new Object();
         _loc1_.tx = current_x - 1;
         _loc1_.ty = current_y;
         _loc4_.push(_loc1_);
      }
      if(isAvailable(current_x + 1,current_y,current_x,current_y))
      {
         _loc1_ = new Object();
         _loc1_.tx = current_x + 1;
         _loc1_.ty = current_y;
         _loc4_.push(_loc1_);
      }
      if(isAvailable(current_x,current_y - 1,current_x,current_y))
      {
         _loc1_ = new Object();
         _loc1_.tx = current_x;
         _loc1_.ty = current_y - 1;
         _loc4_.push(_loc1_);
      }
      if(isAvailable(current_x,current_y + 1,current_x,current_y))
      {
         _loc1_ = new Object();
         _loc1_.tx = current_x;
         _loc1_.ty = current_y + 1;
         _loc4_.push(_loc1_);
      }
      return _loc4_;
   };
   addExp = function(exps)
   {
      _root.machar.myexp += exps;
      if(_root.machar.myexp > 280)
      {
         _root.getAchievement("nachieve",37);
      }
   };
   ratio = 2;
   tele_point = new Array();
   tele_point.m_25_6_1 = "r_25_6_11";
   tele_point.r_25_6_11 = "m_25_6_1";
   tele_point.r_12_11_1 = "s_1_1_1";
   tele_point.s_1_1_1 = "r_12_11_1";
   tele_point.s_2_3_11 = "s_9_4_1";
   tele_point.s_9_4_1 = "s_2_3_11";
   tele_point.s_3_6_1 = "x_9_6_11";
   tele_point.x_9_6_11 = "s_3_6_1";
   tele_point.s_10_6_6 = "s_1_3_1";
   tele_point.s_1_3_1 = "s_10_6_6";
   tele_point.s_4_11_9 = "s_9_8_1";
   tele_point.s_9_8_1 = "s_4_11_9";
   tele_point.s_10_5_2 = "s_9_6_9";
   tele_point.s_9_6_9 = "s_10_5_2";
   tele_point.x_15_1_11 = "r_25_1_1";
   tele_point.r_25_1_1 = "x_15_1_11";
   tele_point.r_11_2_6 = "x_1_5_4";
   tele_point.x_1_5_4 = "r_11_2_6";
   tele_point.x_1_6_11 = "x_3_6_1";
   tele_point.x_3_6_1 = "x_1_6_11";
   tele_point.x_3_1_4 = "x_2_11_4";
   tele_point.x_2_11_4 = "x_3_1_4";
   tele_point.x_3_11_9 = "x_4_1_9";
   tele_point.x_4_1_9 = "x_3_11_9";
   tele_point.x_4_4_7 = "x_4_9_9";
   tele_point.x_4_9_9 = "x_4_4_7";
   tele_point.x_4_7_6 = "x_4_2_2";
   tele_point.x_4_2_2 = "x_4_7_6";
   tele_point.x_4_4_5 = "x_4_7_4";
   tele_point.x_4_7_4 = "x_4_4_5";
   tele_point.x_4_10_2 = "x_4_4_11";
   tele_point.x_4_4_11 = "x_4_10_2";
   tele_point.x_4_11_2 = "x_7_6_6";
   tele_point.x_7_6_6 = "x_4_11_2";
   tele_point.x_3_4_10 = "x_6_6_11";
   tele_point.x_6_6_11 = "x_3_4_10";
   tele_point.x_5_6_11 = "x_6_6_1";
   tele_point.x_6_6_1 = "x_5_6_11";
   tele_point.x_5_6_1 = "x_19_9_6";
   tele_point.x_19_9_6 = "x_5_6_1";
   tele_point.x_9_1_6 = "x_8_11_6";
   tele_point.x_8_11_6 = "x_9_1_6";
   tele_point.x_9_11_11 = "x_10_1_11";
   tele_point.x_10_1_11 = "x_9_11_11";
   tele_point.x_10_10_11 = "x_13_10_1";
   tele_point.x_13_10_1 = "x_10_10_11";
   tele_point.x_13_1_6 = "x_12_11_6";
   tele_point.x_12_11_6 = "x_13_1_6";
   tele_point.x_12_1_2 = "x_11_11_2";
   tele_point.x_11_11_2 = "x_12_1_2";
   tele_point.x_11_4_1 = "x_8_4_11";
   tele_point.x_8_4_11 = "x_11_4_1";
   tele_point.x_16_1_6 = "x_17_11_6";
   tele_point.x_17_11_6 = "x_16_1_6";
   tele_point.x_17_7_4 = "s_10_7_4";
   tele_point.s_10_7_4 = "x_17_7_4";
   tele_point.x_17_5_8 = "m_17_3_8";
   tele_point.x_18_10_10 = "r_17_6_6";
   tele_point.r_17_6_6 = "x_18_10_10";
   tele_point.x_14_6_11 = "r_22_6_8";
   tele_point.r_22_6_8 = "x_14_6_11";
   tele_point.r_6_7_1 = "x_20_6_6";
   tele_point.x_20_6_6 = "r_6_7_1";
   tele_point.m_1_6_10 = "o_1_6_3";
   tele_point.o_1_6_11 = "o_2_9_1";
   tele_point.o_2_9_1 = "o_1_6_11";
   tele_point.p_1_6_11 = "o_2_4_11";
   tele_point.o_2_4_11 = "p_1_6_11";
   tele_point.o_3_11_3 = "o_2_1_3";
   tele_point.o_2_1_3 = "o_3_11_3";
   tele_point.p_1_6_11 = "o_2_4_11";
   tele_point.o_2_4_11 = "p_1_6_11";
   tele_point.p_1_6_1 = "p_2_6_11";
   tele_point.p_2_6_11 = "p_1_6_1";
   tele_point.p_2_11_3 = "p_3_1_3";
   tele_point.p_3_1_3 = "p_2_11_3";
   tele_point.p_3_4_1 = "p_4_4_11";
   tele_point.p_4_4_11 = "p_3_4_1";
   tele_point.p_2_1_10 = "p_9_11_10";
   tele_point.p_9_11_10 = "p_2_1_10";
   tele_point.p_9_3_11 = "p_6_3_1";
   tele_point.p_6_3_1 = "p_9_3_11";
   tele_point.p_9_5_1 = "p_7_5_11";
   tele_point.p_7_5_11 = "p_9_5_1";
   tele_point.p_7_11_4 = "p_8_1_4";
   tele_point.p_8_1_4 = "p_7_11_4";
   tele_point.p_5_6_1 = "p_10_6_11";
   tele_point.p_10_6_11 = "p_5_6_1";
   tele_point.p_10_4_1 = "p_11_4_11";
   tele_point.p_11_4_11 = "p_10_4_1";
   tele_point.p_11_6_1 = "p_12_6_11";
   tele_point.p_12_6_11 = "p_11_6_1";
   tele_point.p_13_11_6 = "p_14_1_6";
   tele_point.p_14_1_6 = "p_13_11_6";
   tele_point.p_14_8_11 = "p_8_8_1";
   tele_point.p_8_8_1 = "p_14_8_11";
   tele_point.p_14_8_11 = "p_8_8_1";
   tele_point.p_8_8_1 = "p_14_8_11";
   tele_point.p_14_6_1 = "p_15_6_11";
   tele_point.m_1_5_9 = "z_1_1_1";
   tele_point.x_21_6_1 = "z_1_1_1";
   tele_point.p_8_10_2 = "z_1_1_1";
   tele_point.x_23_6_1 = "p_8_10_4";
   tele_point.x_24_6_1 = "z_99_1_1";
   fbClientId = "264630163622748";
   x21 = "w46$w46$w46$w46$w46$f10$w45$w45$w45$w45$w45$w46$w46$w46$w46$w36$d4$w36$w45$w45$w45$w45$w46$w46$w46$w46$h12$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f37$w36$w45$w45$w45$w45$";
   x22 = "w46$w46$w46$w46$w46$f10$w45$w45$w45$w45$w45$w46$w46$w46$w46$w36$d4$w36$w45$w45$w45$w45$w46$w46$w46$w46$h11$f3$h12$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f6$w36$w45$w45$w45$w45$";
   x23 = "w46$w46$w46$w46$w46$f7$w45$w45$w45$w45$w45$w46$w46$w46$w46$w36$f5$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$i48$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$d4$w36$w45$w45$w45$w45$w46$w46$w46$w46$h12$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f37$w36$w45$w45$w45$w45$";
   x24 = "w46$w46$w46$w46$w46$f7$w45$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$i48$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f3$w36$w45$w45$w45$w45$w46$w46$w46$w46$w36$f37$w36$w45$w45$w45$w45$";
   floor_version = new Array();
   floor_version.m_5_4_11 = "6_0";
   floor_version.m_5_11_1 = "6_1";
   floor_version.m_6_4_7 = "7_0";
   floor_version.m_6_2_2 = "7_1";
   floor_version.m_7_4_7 = "6_0";
   floor_version.m_7_2_2 = "6_1";
   floor_version.m_7_2_4 = "8_0";
   floor_version.m_7_1_1 = "8_1";
   floor_version.m_8_2_4 = "7_0";
   floor_version.m_8_9_11 = "9_0";
   floor_version.m_8_1_1 = "7_1";
   floor_version.m_8_11_11 = "9_1";
   floor_version.m_9_9_11 = "8_0";
   floor_version.m_9_11_11 = "8_1";
   floor_version.m_10_5_7 = "9_0";
   floor_version.m_10_10_1 = "9_1";
   floor_version.m_20_4_2 = "21_0";
   floor_version.m_20_8_7 = "21_1";
   floor_version.m_21_10_10 = "22_0";
   floor_version.m_21_2_4 = "22_1";
   floor_version.m_22_10_10 = "21_0";
   floor_version.m_22_3_6 = "23_0";
   floor_version.m_22_2_4 = "21_1";
   floor_version.m_22_8_8 = "23_1";
   floor_version.m_23_3_6 = "22_0";
   floor_version.m_23_8_8 = "22_1";
   floor_version.m_24_6_8 = "23_0";
   gachievement = new Array();
   gachievement[0] = "幻之虹币";
   gachievement[1] = "白银狙击手";
   gachievement[2] = "大难不死";
   gachievement[3] = "肉盾";
   gachievement[4] = "起死回生";
   gachievement[5] = "炼金术师";
   gachievement_desc = new Array();
   gachievement_desc[0] = "传说白银一族至高之宝，获得者将会得到白银怪物的无限祝福...";
   gachievement_desc[1] = "白银怪物？在我面前不值一提！";
   gachievement_desc[2] = "哇...不怕不怕...";
   gachievement_desc[3] = "一打十跟本不成问题的呢";
   gachievement_desc[4] = "我感觉死去活来！！";
   gachievement_desc[5] = "什么？我刚刚有撞到什么吗？硬硬的";
   nachievement = new Array();
   nachievement[0] = "冰冷的人";
   nachievement[1] = "命运窥视者";
   nachievement[2] = "攻击姿态";
   nachievement[3] = "防守姿态";
   nachievement[4] = "熔炉";
   nachievement[5] = "冰冷的手";
   nachievement[6] = "三相之力";
   nachievement[7] = "剑大师";
   nachievement[8] = "盾大师";
   nachievement[9] = "捐血站";
   nachievement[10] = "持匙人";
   nachievement[11] = "健谈的人";
   nachievement[12] = "一代宗师";
   nachievement[13] = "宝石磺工";
   nachievement[14] = "国家大事";
   nachievement[15] = "职业冒险家";
   nachievement[16] = "开采磺工";
   nachievement[17] = "心灵相通";
   nachievement[18] = "天上之住民";
   nachievement[19] = "透视";
   nachievement[20] = "小叮当";
   nachievement[21] = "异常状态";
   nachievement[22] = "攻略本";
   nachievement[23] = "神之防护";
   nachievement[24] = "出门靠朋友";
   nachievement[25] = "投入战斗";
   nachievement[26] = "见习剑士";
   nachievement[27] = "防守入门";
   nachievement[28] = "圣水加护";
   nachievement[29] = "圣神的加护";
   nachievement[30] = "弒神者";
   nachievement[31] = "勇者斗恶龙";
   nachievement[32] = "智能施法";
   nachievement[33] = "我不打了！";
   nachievement[34] = "病入膏肓";
   nachievement[35] = "凝神储息";
   nachievement[36] = "大屠杀";
   nachievement[37] = "学有所成";
   nachievement[38] = "守财奴";
   nachievement_desc = new Array();
   nachievement_desc[0] = "不要离我这么远嘛...虽然我的身体很冰...";
   nachievement_desc[1] = "我从水晶球中看到我的命运了...什么？！这水晶球不是这样使用的吗？";
   nachievement_desc[2] = "再硬的东西我都打得破！来试试看吧！";
   nachievement_desc[3] = "有人能打破我的防守吗？";
   nachievement_desc[4] = "有了这东西打白银怪物就很有效率了";
   nachievement_desc[5] = "呼...手很冰...";
   nachievement_desc[6] = "白银怪物？杀个稀巴烂！";
   nachievement_desc[7] = "我的剑技很华丽吧";
   nachievement_desc[8] = "你有什么方法攻击我都有方法防守！";
   nachievement_desc[9] = "卖血！卖血！有人买吗？";
   nachievement_desc[10] = "这些钥匙是开哪些门的？";
   nachievement_desc[11] = "我真的很喜欢跟别人说个不停，不好了！忘了要先做正经事...";
   nachievement_desc[12] = "我要开班授徒的话有人会来加入吗？";
   nachievement_desc[13] = "干了这么久磺工，终于发现好东西了～～";
   nachievement_desc[14] = "什么事都不比国家大事重要吧！";
   nachievement_desc[15] = "去冒险就是要做足准备！";
   nachievement_desc[16] = "嗄嗄...采矿其实颇辛苦的";
   nachievement_desc[17] = "我知道你在想什么！";
   nachievement_desc[18] = "传说以前的人都是能在空中飞翔的";
   nachievement_desc[19] = "嘻嘻...什么都看到了...";
   nachievement_desc[20] = "你其实是小叮当吧？！";
   nachievement_desc[21] = "初尝异常状态...感觉不错(嗯)";
   nachievement_desc[22] = "你一定是看着攻略玩的！";
   nachievement_desc[23] = "我的防御像神一般！直到我中了一箭...";
   nachievement_desc[24] = "在家靠父母，出门靠朋友！";
   nachievement_desc[25] = "热身差不多完毕了！！";
   nachievement_desc[26] = "真想快点试试学到的剑术！";
   nachievement_desc[27] = "防守？是这样这样的吗？";
   nachievement_desc[28] = "感谢圣水的帮助！";
   nachievement_desc[29] = "我简直像受到圣神般的帮助";
   nachievement_desc[30] = "遇神杀神！！谁也阻不到我！";
   nachievement_desc[31] = "这是传说中的恶龙吗？太强大了";
   nachievement_desc[32] = "用技也要用得有技巧有智慧！你说对不？";
   nachievement_desc[33] = "很麻烦！我不打了！！！！！！！！！！！";
   nachievement_desc[34] = "谁可来救救我.....啊！原来我袋中有药...";
   nachievement_desc[35] = "......暂先时不要影响我......";
   nachievement_desc[36] = "杀啊杀啊，所有怪物都逃不出我的手掌心！哈哈";
   nachievement_desc[37] = "只学不实践的话还是不太足够吧？";
   nachievement_desc[38] = "钱要用才是钱！钱！";
   bachievement = new Array();
   bachievement[0] = "技师";
   bachievement[1] = "白银法师";
   bachievement[2] = "黄金战士";
   bachievement[3] = "白银爆弹";
   bachievement[4] = "黄金牧师";
   bachievement_desc = new Array();
   bachievement_desc[0] = "照着这个进度，我很快就可以完成了吧？！";
   bachievement_desc[1] = "白银史莱姆法师果然很难对付！";
   bachievement_desc[2] = "...我快记不住这个合成表！！";
   bachievement_desc[3] = "几乎被炸个稀巴烂...";
   bachievement_desc[4] = "这就是传说中的黄金史莱姆牧师吗？！给我补血！我要血！！";
}
normalBonusMax = 15;
bonusMax = 30;
bonusMap;
bonusStartHP = 0;
bonusEndHP = 0;
bonusMonsterCount = 0;
bonusItemCount = 0;
enterBonusHP = 0;
wtower = "m";
wf = 1;
wtver = "";
currx = 6;
curry = 11;
control = "normal";
debug = 0;
fbShareInfo = new Object();
manevent = "11111111111111111";
itemlist = "000000000000000";
mapevent = "10111111111100000000000000";
gachieve = "000000";
nachieve = "000000000000000000000000000000000000000";
bachieve = "00000";
playtime = 0;
keynum = 0;
needmo1 = 20;
needmo2 = 50;
criatk = 10;
cridef = 40;
canfly = 1;
cansave = 1;
deepestm = 1;
deepestr = 25;
deepests = 1;
deepestbonus = 1;
help_book = true;
sword = new Array();
sword[0] = 0;
sword[1] = 0;
sword[2] = 0;
sword[3] = 0;
sword[4] = 0;
shield = new Array();
shield[0] = 0;
shield[1] = 0;
shield[2] = 0;
shield[3] = 0;
shield[4] = 0;
sweq = -1;
sheq = -1;
inrank = 0;
prinx = 0;
priny = 0;
addseed = random(1000);
seedtimes = 0;
bonus = 0;
maxtired = 20;
regen_amount = 5;
token = getToken(5);
kocount = 0;
balleffect = 0;
savemetoken = "";
savemetimes = 3;
poisondmg = 0;
fbtoken = "";
fbusername = "";
showing_achievement = false;
pending_achievement = new Array();
record;
saved = false;
diereason = "";
quickaction = "";
blocking = 0;
nosave = 0;
nowbgm = "";
monsdetail = new Array();
swname = new Array();
swname[0] = "凡骨";
swname[1] = "流石";
swname[2] = "深红";
swname[3] = "天灵";
swname[4] = "皇者";
swki = new Array();
swki[0] = 1;
swki[1] = 1;
swki[2] = 1;
swki[3] = 2;
swki[4] = 2;
swtir = new Array();
swtir[0] = 10;
swtir[1] = 4;
swtir[2] = 4;
swtir[3] = 8;
swtir[4] = 30;
swdescri = new Array();
swdescri[0] = "伤害*1.5，暂时将 ([VALUE1]) 防御力转换为 ([VALUE2]) 攻击力，但给予的伤害少于 ([VALUE1]) 就没有效果。";
swdescri[1] = "伤害*1.3，吸取怪物的气息。";
swdescri[2] = "伤害*0.8，攻击不会致命，敌人所受伤害*0.3 会回复在自己身上。";
swdescri[3] = "伤害*1.8，能使怪物感到疲劳。";
swdescri[4] = "伤害*5，但不会致命。使用后给予敌人的伤害为 1。";
shname = new Array();
shname[0] = "镜膜盾";
shname[1] = "结晶盾";
shname[2] = "反射盾";
shname[3] = "精灵罩";
shname[4] = "贤者结界";
shki = new Array();
shki[0] = 1;
shki[1] = 2;
shki[2] = 1;
shki[3] = 2;
shki[4] = 2;
shtir = new Array();
shtir[0] = 3;
shtir[1] = 12;
shtir[2] = 3;
shtir[3] = 9;
shtir[4] = 2;
shdescri = new Array();
shdescri[0] = "所受的伤害除以2.5。";
shdescri[1] = "所受的伤害除以1.5，敌人下回合不能行动。";
shdescri[2] = "所受的伤害除以1.3。\n敌人同时会受到伤害，\n给予伤害=([VALUE2])+所受伤害除以2.6。一些特殊效果亦能反射。";
shdescri[3] = "提升 ([VALUE1]) 防御力，效果可抵挡3 次攻击。";
shdescri[4] = "使出后，所承受的伤害*1.5 会回复在公主身上。";
tmsg = new Array();
tmsg.id = new Array();
tmsg.name = new Array();
tmsg.id[0] = "mypiconly";
tmsg.id[1] = "prinpic";
tmsg.name[0] = "勇者";
tmsg.name[1] = "公主";
if(_root.gametype == "bonus")
{
   _root.enableEvent("itemlist",6);
   _root.enableEvent("itemlist",7);
   _root.enableEvent("itemlist",8);
   wtower = "x";
   wf = 21;
}
