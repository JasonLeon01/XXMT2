talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "m_1_8_2")
   {
      msg.name[2] = "识别老人";
      if(_root.triggerEvent("manevent",0))
      {
         msg.msg.push("2啊！是你，你还装备着这件勇者之甲呢。");
         msg.msg.push("0是上次替我识别的老伯！");
         msg.msg.push("2每当国家有难时你也会出现，或许你是我国的救星！");
         msg.msg.push("0不敢当！但我倒想知道这塔是什么一回事。");
         msg.msg.push("2我也不清楚。不过这塔被一些神秘的力量笼罩着，\n在上一次得到的力量到现在似乎变得没有用了。");
         msg.msg.push("0难怪我一进来了就再感觉不到我的力量了。");
         msg.msg.push("2那么你要小心了。有任何关于识别的事可以找我！");
         msg.msg.push("0谢谢你。");
      }
      else
      {
         msg.msg.push("2路上要小心。\n有任何关于识别的事可以找我！");
      }
   }
   else if(mapkey == "m_2_2_7")
   {
      msg.name[2] = "老人";
      if(_root.triggerEvent("manevent",1))
      {
         _root.keynum += 3;
         msg.msg.push("2我就知你会再来！没见三个月，没有忘记我是谁吧？");
         msg.msg.push("0你是……是卖随意门的老伯。");
         msg.msg.push("2哈哈哈，还记得我呢，真高兴！");
         msg.msg.push("2闲话短说，你面前的墙要用随意门来毁，面向它按 T 键就可以了，没有忘记用法吧？");
         msg.msg.push("0当然没有。");
         msg.msg.push("2好，免费送你一些随意门吧！以后要小心呢。");
         msg.msg.push("2随意门不足时可回来找我。");
         msg.msg.push("9取得随意门X3");
      }
      else
      {
         _root.control = "selecting";
         _root.attachMovie("wdoorshop","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
   }
   else if(mapkey == "m_5_1_1")
   {
      msg.name[2] = "神秘老人";
      if(_root.triggerEvent("manevent",2))
      {
         msg.msg.push("2是黄金色羽根！你居然拥有这么贵重的东西。");
         msg.msg.push("0这是以前某人给我的。");
         msg.msg.push("2不过它现在已没有了光泽哩。");
         msg.msg.push("0对，我一进来就变成这个样了。\n而且也不能用了。");
         msg.msg.push("2呵呵，原来你还知道它的用法。\n好吧，我这条首饰有着令它重新活跃起来的力量。");
         msg.msg.push("2既然我们这么有缘份，我就替你修理好它吧！\n经由这首饰的特殊物料修理后，这羽根还会得到千里眼的能力！");
         msg.msg.push("0那太好了！谢谢你");
         msg.msg.push("8getAchievement-nachieve-18");
         msg.msg.push("9修理好黄金色羽根，按 F 就可启动能力。");
         _root.enableEvent("itemlist",1);
      }
      else
      {
         msg.msg[0] = "2飞翔吧，小兄弟！哈哈哈。";
      }
   }
   else if(mapkey == "m_7_4_1")
   {
      msg.name[2] = "老人";
      msg.msg.push("2气息在战斗中会透过攻防来增加，当气息条达至上限就能增加一点气息以供使出技能之用！");
      msg.msg.push("2而你气息条的上限是( " + _root.machar.maxcharge + " )。");
   }
   else if(mapkey == "m_11_10_11")
   {
      msg.name[2] = "亲切老人";
      if(_root.triggerEvent("manevent",4))
      {
         msg.msg.push("2小兄弟你等一下。\n你胸前的这个不就是心镜吗？");
         msg.msg.push("0啊，是的。");
         msg.msg.push("2而且你还是个战士...大概你也知道了它的基本用法吧？");
         msg.msg.push("0没错，只要有它就可以查看怪物的能力，是个十分方便的东西。");
         msg.msg.push("2呵呵呵，那我教你它的隐藏用法吧！\n在往后的冒险中一定能帮到你的。");
         msg.msg.push("2只要你在发动它的功能后再注入一点力量，那么你就能看到更深入的预测资料啊！");
         msg.msg.push("2具体用法是按了 D 后再按一次 D 。记住了？");
         msg.msg.push("0都记住了，谢谢！");
         msg.msg.push("8getAchievement-nachieve-19");
         msg.msg.push("9懂得使用心镜的隐藏功能。");
         _root.enableEvent("itemlist",0);
      }
      else
      {
         msg.msg.push("2具体用法是按了 D 后再按一次 D 。\n之后你就能看到更深入的预测资料，记住了？");
         msg.msg.push("0都记住了，谢谢！");
      }
   }
   else if(mapkey == "m_14_11_3")
   {
      msg.name[2] = "学者";
      msg.msg.push("2防御临界值是一门高深的学问哩！");
      msg.msg.push("2当你的防御力比\n(怪物的攻击力+此临界值)\n高，那么它也只能替你抓痒！哈哈。");
      msg.msg.push("2覝时你的防御临界值是: " + _root.cridef);
   }
   else if(mapkey == "m_20_11_11")
   {
      msg.name[2] = "老人";
      msg.msg.push("2你知道什么是攻击临界值吗？");
      msg.msg.push("0这是什么？");
      msg.msg.push("2当怪物的防御力比\n(你的攻击力+临界值)\n高，这时你就一点也伤不了它！");
      msg.msg.push("2覝时你的攻击临界值是: " + _root.criatk);
   }
   else if(mapkey == "m_25_5_2" || mapkey == "m_25_5_3")
   {
      msg.name[2] = "识别老人";
      if(_root.triggerEvent("manevent",7))
      {
         msg.msg.push("2怎么气喘喘的？\n发生了什么事吗？");
         msg.msg.push("0原来你来了这里。\n刚刚魔王把第一层毁了！现在这里没有出口了！");
         msg.msg.push("2哈哈哈！幸好我赶得及离开呢！");
         msg.msg.push("2不过出口没了真的很糟糕...但在我后面有个魔法阵...\n看起来应该是个传送点，你就去看看吧！");
         msg.msg.push("0好的！那么我们有机会再见！");
         msg.msg.push("2慢着慢着，你身后的就是公主吗？");
         msg.msg.push("1对，我就是。");
         msg.msg.push("2你头上的饰物...我不会看错的。\n一定是能量转换器！");
         msg.msg.push("1这个...？有什么特别用途的吗？");
         msg.msg.push("2当然了！这个东西能够将这位勇者的体力转化成你的体力。\n在往后的冒险应该用得着的。");
         msg.msg.push("0谢谢你！你又一次帮了我们一个大忙。");
         msg.msg.push("2别说这么多了，你们先走吧，我之后就会赶上来了。");
         msg.msg.push("8chgrid-h2-" + idx + "-" + (idy - 1));
         msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
         msg.msg.push("8getAchievement-nachieve-17");
         msg.msg.push("9识别了能量转换器，按 g 使用");
         _root.enableEvent("itemlist",9);
      }
      else if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
      {
         msg.msg.push("2看来你是集齐「三相之力」了！把白银系的怪物杀个痛快吧！哈哈哈");
         msg.msg.push("2如有关于识别的事情可来找我！");
         msg.msg.push("0谢谢你。");
      }
      else if(_root.checkEvent("itemlist",6) || _root.checkEvent("itemlist",7) || _root.checkEvent("itemlist",8))
      {
         msg.msg.push("2啊！你找到个好东西了！");
         msg.msg.push("0这支像手杖的东西有什么用吗？");
         msg.msg.push("2古时的人们叫这个做「三相之力」，它封印着强大的能量，是唯一能对付白银系怪物的武器！\n");
         msg.msg.push("2当然这样的东西一共有三件，你要全部集齐后，才可以与它们对抗！");
         msg.msg.push("2但可惜的是这些能量只对白银系怪物有效，对一般怪物是没有任何效果的。");
         msg.msg.push("0不要紧，只要是能应付白银系怪物便已很足够了！");
         msg.msg.push("2那快快集齐它们吧！对你的冒险会有很大的帮助！");
      }
      else
      {
         msg.msg.push("2路上要小心。\n有任何关于识别的事可以找我！");
      }
      if(_root.balleffect == 1)
      {
         msg.msg.push("2等等！你这个不是「火神之水晶球」吗？");
         msg.msg.push("0呀...好像是，这东西有什么能力吗？");
         msg.msg.push("2当然！以我鉴定这个水晶球会与公主的头饰产生共鸣而获得能力！");
         msg.msg.push("2而「火神之水晶球」是掌管火炎，被称为拥有破坏力量之神的水晶球，当公主被攻击时会将少量伤害反射到怪物身上！");
         msg.msg.push("2另外主角更会得到「剑技大师」的力量！不需再用体力转换剑技，而且在战斗中更可使用所有剑技！");
         msg.msg.push("0太好了！这对我们的冒险有极大帮助！谢谢你！");
         msg.msg.push("2不用客气！");
         msg.msg.push("8enableprineffect-1");
         msg.msg.push("9获得「火神」之能力！");
         _root.balleffect = 4;
      }
      else if(_root.balleffect == 2)
      {
         msg.msg.push("2咦！你这个不是「海王之水晶球」吗？");
         msg.msg.push("0呀...好像是叫这个的，这东西有什么能力吗？");
         msg.msg.push("2当然！以我鉴定这个水晶球能与公主的头饰产生共鸣而获得新的能力！");
         msg.msg.push("2而「海王之水晶球」是掌管大海，拥有防守力量之神的水晶球，当公主被攻击时怪物会感到疲劳啊！");
         msg.msg.push("2另外主角更会得到「防御术大师」的力量！不需再用体力转换防御术，而且在战斗中更可使用所有防御术！");
         msg.msg.push("0太好了！这对我们的冒险有极大帮助！谢谢你！");
         msg.msg.push("2不用客气！");
         msg.msg.push("8enableprineffect-2");
         msg.msg.push("9获得「海王」之能力！");
         _root.balleffect = 4;
      }
      else if(_root.balleffect == 3)
      {
         msg.msg.push("2等等！这个是「树精之水晶球」！你弄到好东西了！");
         msg.msg.push("0难道这东西有什么特别的能力吗？");
         msg.msg.push("2当然！以我鉴定这个水晶球会与公主的头饰产生共鸣而获得能力！");
         msg.msg.push("2而「树精之水晶球」是掌管大地，拥有精气力量之神的水晶球，当公主被攻击时会增加主角的气息！");
         msg.msg.push("2另外主角更会得到「再生之力」的力量！转换剑技或防御术时不需要再用体力了！");
         msg.msg.push("0太好了！这对我们的冒险有极大帮助！谢谢你！");
         msg.msg.push("2不用客气！");
         msg.msg.push("8enableprineffect-3");
         msg.msg.push("9获得「树精」之能力！");
         _root.balleffect = 4;
      }
      if(_root.checkEvent("itemlist",13))
      {
         msg.msg.push("2怎么又气喘喘的？\n这次又发生了事吗？");
         msg.msg.push("0嗄嗄嗄...这边的魔神被我解决了！可是魔界的大军早已朝我们的地方入侵！我们要赶回去了！");
         msg.msg.push("2这可不得了啊！但是你们之前不是说这边的出口不是被毁掉了吗？怎样回来这里？");
         msg.msg.push("1我们被迷惑了...真正的出口真的是我进来的地方...");
         msg.msg.push("2那就奇怪了，我看在一楼那里还是空空如也的...应该没有什么出口才对...");
         msg.msg.push("2咦？慢着！这不是传说中的「风之翼」吗？！");
         msg.msg.push("0这东西是在魔神身上捡回来的，难道它有用吗？");
         msg.msg.push("2说不定呢！听说古代的人是用这个东西来飞行的！说不定你们从一楼那里往下飞就可以找到出口！！");
         msg.msg.push("0很好！那我现在就去一楼了！");
         msg.msg.push("2好！我也去那里视察一下，我先到一楼等你们过来！");
         msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
         _root.m1 = "w3$w34$w34$w3$w3$f2$w3$w34$w34$w3$w34$w3$w34$w34$w34$w34$f3$w34$w3$w34$w34$w34$w34$w34$w34$w34$f3$f3$w3$w34$w34$w34$w3$w3$w34$w3$w34$f3$f3$f3$w34$w3$w34$w3$w34$w34$w3$w3$w34$f3$f6$w3$w3$w34$w34$w3$w34$w3$w34$w34$f3$w3$w34$w34$w34$w3$w34$w34$w34$w34$w3$f3$w34$w34$w3$w34$w3$w34$w3$w34$w34$f6$f3$w3$w34$w34$w34$w34$w34$w34$w3$w34$f3$f3$w34$w34$w34$w34$w34$w34$w34$w34$w3$w34$f3$w34$w34$w34$w34$w34$w3$w34$w3$w34$w3$h2$w3$w34$w34$w34$w34$";
      }
   }
   else if(mapkey == "r_24_1_3")
   {
      msg.name[2] = "阴险老人";
      msg.msg.push("2听说这座塔中有几颗极珍贵的水晶球，据闻这些水晶球充满灵气，放置的地方因灵气影响而充满水份。但还没有找到它们的人...");
      msg.msg.push("2这么珍贵的东西要是能让我找到的话...\n嘿嘿。");
   }
   else if(mapkey == "r_16_8_7")
   {
      msg.name[2] = "沧桑老人";
      msg.msg.push("2传说很久很久以前，一位勇者杀掉一条黄金色的恶龙后得到一件威力强大无比的神器。");
      msg.msg.push("2自此他就天下无敌了！...完");
      msg.msg.push("2怎么可能...恶龙怎会杀得掉啊！骗小孩子的故事！");
   }
   else if(mapkey == "m_1_6_11")
   {
      msg.name[2] = "识别老人";
      if(_root.checkEvent("itemlist",13) && _root.triggerEvent("manevent",14))
      {
         msg.msg.push("2你终于来了。经我鉴定，在这里下边有出口的可能性很高，怎样？试试在这里往下飞吧？");
         msg.msg.push("0我急不及待了！");
         msg.msg.push("2先别急，如果你飞了下去后很可能回不来了！你想想这边有没有什么事情未解决吧。");
         msg.msg.push("2当你决定好时再来找我，到时我会教你如何使用风之翼飞下去了。");
         msg.msg.push("0好的谢谢你！");
      }
      else if(_root.balleffect == 1)
      {
         msg.msg.push("2等等！你这个不是「火神之水晶球」吗？");
         msg.msg.push("0呀...好像是，这东西有什么能力吗？");
         msg.msg.push("2当然！以我鉴定这个水晶球会与公主的头饰产生共鸣而获得能力！");
         msg.msg.push("2而「火神之水晶球」是掌管火炎，被称为拥有破坏力量之神的水晶球，当公主被攻击时会将少量伤害反射到怪物身上！");
         msg.msg.push("2另外主角更会得到「剑技大师」的力量！不需再用体力转换剑技，而且在战斗中更可使用所有剑技！");
         msg.msg.push("0太好了！这对我们的冒险有极大帮助！谢谢你！");
         msg.msg.push("2不用客气！");
         msg.msg.push("8enableprineffect-1");
         msg.msg.push("9获得「火神」之能力！");
         _root.balleffect = 4;
      }
      else if(_root.balleffect == 2)
      {
         msg.msg.push("2咦！你这个不是「海王之水晶球」吗？");
         msg.msg.push("0呀...好像是叫这个的，这东西有什么能力吗？");
         msg.msg.push("2当然！以我鉴定这个水晶球能与公主的头饰产生共鸣而获得新的能力！");
         msg.msg.push("2而「海王之水晶球」是掌管大海，拥有防守力量之神的水晶球，当公主被攻击时怪物会感到疲劳啊！");
         msg.msg.push("2另外主角更会得到「防御术大师」的力量！不需再用体力转换防御术，而且在战斗中更可使用所有防御术！");
         msg.msg.push("0太好了！这对我们的冒险有极大帮助！谢谢你！");
         msg.msg.push("2不用客气！");
         msg.msg.push("8enableprineffect-2");
         msg.msg.push("9获得「海王」之能力！");
         _root.balleffect = 4;
      }
      else if(_root.balleffect == 3)
      {
         msg.msg.push("2等等！这个是「树精之水晶球」！你弄到好东西了！");
         msg.msg.push("0难道这东西有什么特别的能力吗？");
         msg.msg.push("2当然！以我鉴定这个水晶球会与公主的头饰产生共鸣而获得能力！");
         msg.msg.push("2而「树精之水晶球」是掌管大地，拥有精气力量之神的水晶球，当公主被攻击时会增加主角的气息！");
         msg.msg.push("2另外主角更会得到「再生之力」的力量！转换剑技或防御术时不需要再用体力了！");
         msg.msg.push("0太好了！这对我们的冒险有极大帮助！谢谢你！");
         msg.msg.push("2不用客气！");
         msg.msg.push("8enableprineffect-3");
         msg.msg.push("9获得「树精」之能力！");
         _root.balleffect = 4;
      }
      else
      {
         _root.control = "selecting";
         _root.attachMovie("wexitdecide","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
   }
   else if(mapkey == "o_3_5_2")
   {
      _root.control = "selecting";
      _root.attachMovie("wlastexpshop","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
