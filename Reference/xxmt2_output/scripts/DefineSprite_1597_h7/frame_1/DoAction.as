talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "m_3_6_4")
   {
      msg.name[2] = "健壮老人";
      msg.msg.push("2这塔里有一些剑技和防御术秘籍，\n如果你能找到并学会，必定对你的冒险有莫大帮助。");
      msg.msg.push("2但要熟练这些秘籍恐怕要花上数年时间啊。");
      msg.msg.push("0可是我没这么多时间了！");
      msg.msg.push("2暂时学懂也不是没办法，只要损耗一点点生命就可暂时使用其中一种了。");
      msg.msg.push("2当然这应急方案有它的弊端，就是要转用其它秘籍就必需再花上生命才可。");
      msg.msg.push("0这样也好！谢谢提醒");
      msg.msg.push("2而且使用它们的前提是要你有足够的等级。\n实战经验不足就驾驭不了，是个很简单的道理呢。");
   }
   else if(mapkey == "m_7_4_9")
   {
      msg.name[2] = "持剑老人";
      msg.msg.push("2你知道什么是剑技吗？");
      msg.msg.push("2剑技是很有用的东西，不同剑技会有不同效果。");
      msg.msg.push("2当学会剑技后，按 w 键就可进入装备页了。");
      msg.msg.push("2在战斗中，按 z 键就发动已装备的剑技。");
   }
   else if(mapkey == "m_17_6_1" || mapkey == "m_17_7_1")
   {
      msg.name[2] = "老人";
      if(_root.checkEvent("manevent",9))
      {
         if(_root.map.p3_5.maptype != "m2")
         {
            _root.triggerEvent("manevent",9);
            msg.msg.push("2你把那条龙干掉了吗？");
            msg.msg.push("2我没看错人，你果然很强！这个国家的将来全靠你了！");
         }
         else if(_root.machar.mylv >= 26)
         {
            _root.triggerEvent("manevent",9);
            msg.msg.push("2没见一阵子，看来确是变强了很多！");
            msg.msg.push("2告诉你一个秘密吧，我身后这里有秘道能通往墙壁的对面。\n那你就可以不挑战恶龙就能取得里面的剑技书了。");
            msg.msg.push("0真的？！谢谢你！");
            msg.msg.push("8chgrid-h7-" + (idx + 1) + "-" + idy);
            msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
         }
         else
         {
            msg.msg.push("2这座塔有很多以前没有出现过的凶恶怪物，实力不足的话一下子就会被干掉呢。");
            msg.msg.push("2这位战士，看你的潜质你的实力应该不只这样的。");
            msg.msg.push("2不过以你现在的能力还不够给我帮你提升呢，到你等级再高一点时再来找我吧！");
         }
      }
      else
      {
         msg.msg.push("2勇士加油！这个国家就靠你了！");
      }
   }
   else if(mapkey == "m_20_5_7")
   {
      msg.name[2] = "神秘老人";
      msg.msg.push("2除了剑技外，防御术也是十分有用的护身之术。");
      msg.msg.push("2在你学会后，可因应情况发动防御术来减少伤害！某些防御术还有特殊效果啊！");
      msg.msg.push("2当然你也只能装备一种防御术。\n当学会防御术后，按 h 键就可进入装备页了。");
      msg.msg.push("2在战斗中，按 x 键就发动已装备的防御术。");
   }
   else if(mapkey == "r_24_11_1")
   {
      msg.name[2] = "老人";
      msg.msg.push("2这塔有一种很难对付的怪物！我们称它为白银系怪物。因为要使用特殊的战斗方式才能战胜它们。");
      msg.msg.push("2但要取胜也不是易事，你必需有必死的决心去挑战它们！\n战况不妙时就按 Q 逃跑吧。");
   }
   else if(mapkey == "r_22_10_10")
   {
      _root.control = "selecting";
      _root.attachMovie("wdoctor","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   else if(mapkey == "r_18_1_10")
   {
      msg.name[2] = "老人";
      msg.msg.push("2静静说给你听，异常状态只会同时有一种。\n就是说当你中毒时不会衰弱，反之亦然。多多注意啊！");
   }
   else if(mapkey == "r_12_1_9")
   {
      msg.name[2] = "神秘老人";
      if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
      {
         msg.msg.push("2在跟白银史莱姆王战斗时，它会随机发出三种攻击波动，分别代表不同属性的攻击。");
         msg.msg.push("2蓝色尖刺状代表魔力量的邪恶波动，红色像音波状代表妖精力量的精神波动，绿色钟罩形代表神圣力量的神圣波动，");
         msg.msg.push("2你必需要选择相克的力量来抵抗它的攻击，");
         msg.msg.push("2以这个相克顺序去抵抗它的攻击：圣 > 魔 > 妖 > 圣 ...");
         msg.msg.push("2当成功抵抗波动就能给予它伤害，相反就会被伤害了！");
         msg.msg.push("0这情报很有用！谢谢你");
      }
      else
      {
         msg.msg.push("2说个秘密你听，我知道跟白银史莱姆王的战斗方法！\n但你必先要有「三相之力」的力量。");
      }
   }
   else if(mapkey == "r_7_1_9")
   {
      msg.name[2] = "健壮老人";
      if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
      {
         msg.msg.push("2与黄金史莱姆王战斗时，你会看到一堆力量球会滚出来，依照相同属性的法则，不断将首个球打破直至没有余下的球就能给予它伤害了。");
         msg.msg.push("2但如果你使用错误的力量来抵消力量球或是指定时间内不能全部消除时，你就会受伤害了！请留意！");
         msg.msg.push("0我明白了！");
      }
      else
      {
         msg.msg.push("2这里有里很凶恶的怪物叫作黄金史莱姆王，你必需知道跟它们战斗的方法！\n不过待你拥有「三相之力」再说吧。");
      }
   }
   else if(mapkey == "r_5_1_1")
   {
      _root.control = "selecting";
      _root.attachMovie("wsilvershop","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
