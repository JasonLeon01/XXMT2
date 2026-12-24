onme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = false;
   msg = _root.tmsg;
   msg.msg = new Array();
   if(mapkey == "m_1_6_10")
   {
      if(_root.triggerEvent("mapevent",0))
      {
         showdialog = true;
         msg.msg.push("0？\n为何一进来了这座塔就感觉不到自己的力量！？");
         msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
      }
      else if(_root.triggerEvent("mapevent",1))
      {
         showdialog = true;
         msg.id[2] = "m42";
         msg.name[2] = "魔王‧格勒第";
         msg.msg.push("0是你！");
         msg.msg.push("2呵呵，想不到还有交手的机会。");
         msg.msg.push("0慢着！我没有与你交手的理由！");
         msg.msg.push("2话不是这么说哩...阻止公主被带走，消灭入侵者是我复活前的承诺，\n也是复活后的使命。");
         msg.msg.push("2而且你也看到吧？这里并没有入任何出口...\n因为你一进来已踏入了镜塔之中，就是说这里并不是真正的魔塔。");
         msg.msg.push("2真正的出口在哪里，待你赢了我再说吧！");
         msg.msg.push("0可恶...好！我要来了！");
         msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
      }
   }
   else if(mapkey == "m_1_5_2")
   {
      if(_root.triggerEvent("mapevent",2))
      {
         showdialog = true;
         msg.id[2] = "m32";
         msg.name[2] = "史莱姆";
         msg.msg.push("2噜噜噜噜...依...");
         msg.msg.push("0这只史莱姆看起来好像很可怜呢...");
         msg.msg.push("0还是不干掉它比较好吧...？");
         msg.msg.push("2鸣...");
         msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
      }
   }
   else if(mapkey == "m_17_3_6")
   {
      if(_root.checkEvent("mapevent",4) && _root.checkEvent("itemlist",12) && _root.map.p3_5.maptype == "m2")
      {
         showdialog = true;
         msg.id[2] = "m2";
         msg.name[2] = "恶龙";
         msg.msg.push("1呀！宝石锄头被龙吃掉了！");
         msg.msg.push("0怎么会！它是自动走出来被龙吃的！");
         msg.msg.push("0等等...这条恶龙有点异样啊");
         msg.msg.push("2吼吼吼吼吼吼吼吼吼吼吼吼吼！！！！！！");
         msg.msg.push("8chgrid-m71-3-5");
         msg.msg.push("8chgrid-w43-2-5");
         msg.msg.push("8chgrid-w44-4-5");
         msg.msg.push("8chgrid-w40-2-4");
         msg.msg.push("8chgrid-w41-3-4");
         msg.msg.push("8chgrid-w42-4-4");
         msg.msg.push("8chgrid-w37-2-3");
         msg.msg.push("8chgrid-w38-3-3");
         msg.msg.push("8chgrid-w39-4-3");
         _root.triggerEvent("mapevent",4);
         _root.triggerEvent("itemlist",12);
      }
   }
   else if(mapkey == "r_25_1_4")
   {
      if(_root.triggerEvent("mapevent",3))
      {
         showdialog = true;
         msg.id[2] = "m33";
         msg.name[2] = "红色史莱姆";
         msg.msg.push("2噜噜噜噜噜！噜！");
         msg.msg.push("0？？？");
         msg.msg.push("2噜噜噜呀！");
         msg.msg.push("0啊！是条秘道呢。");
         msg.msg.push("1这只史莱姆好像很感激你似的。");
         msg.msg.push("0噢，难道我有做了什么好事吗？\n想不起...");
         msg.msg.push("8chgrid-f3-" + idx + "-" + idy);
         msg.msg.push("8chgrid-f3-1-3");
         msg.msg.push("8chgrid-f3-1-2");
         msg.msg.push("8chgrid-f10-1-1");
      }
   }
   else if(mapkey == "x_14_6_5")
   {
      if(_root.checkEvent("itemlist",10))
      {
         showdialog = true;
         msg.msg.push("0什么回事？！我身上的魔法冰块好像被什么吸了出来！");
         msg.msg.push("1啊！你看看妖精之泉！");
         _root.triggerEvent("itemlist",10);
         msg.msg.push("8chgrid-s4-3-1");
         msg.msg.push("8chgrid-s4-4-1");
         msg.msg.push("8chgrid-s4-5-1");
         msg.msg.push("8chgrid-s4-6-1");
         msg.msg.push("8chgrid-s4-7-1");
         msg.msg.push("8chgrid-s4-8-1");
         msg.msg.push("8chgrid-s4-9-1");
         msg.msg.push("8chgrid-s4-4-2");
         msg.msg.push("8chgrid-s4-5-2");
         msg.msg.push("8chgrid-s4-6-2");
         msg.msg.push("8chgrid-s4-7-2");
         msg.msg.push("8chgrid-s4-8-2");
         msg.msg.push("8chgrid-s4-5-3");
         msg.msg.push("8chgrid-s4-6-3");
         msg.msg.push("8chgrid-s4-7-3");
         msg.msg.push("8chgrid-s4-5-4");
         msg.msg.push("8chgrid-s4-6-4");
         msg.msg.push("8chgrid-s4-7-4");
      }
   }
   else if(mapkey == "r_1_6_2")
   {
      if(_root.triggerEvent("mapevent",5))
      {
         showdialog = true;
         msg.id[2] = "m62";
         msg.name[2] = "魔神‧些多";
         msg.msg.push("2这位冒险家战士，看来你的运气很不错！竟然有命来到这里！");
         msg.msg.push("0还没离开这儿我怎能死掉呀！快告诉我出口在哪里！");
         msg.msg.push("2我有一个更好的提案，待我把你们给解决掉后再引导你们回去不是比较简单吗？哈哈哈...");
         msg.msg.push("0那就让我领教你的本领吧！要上了！");
         msg.msg.push("1好的！我在旁支援你！");
         msg.msg.push("2很大的口气嘛！就看看你们能把我怎样！");
      }
   }
   else if(mapkey == "o_1_6_9")
   {
      if(_root.triggerEvent("mapevent",9))
      {
         showdialog = true;
         msg.msg.push("0看！是出口！原来魔塔只是被他们传送了到半空中而已！");
         msg.msg.push("1我们快回皇宫看看吧！");
         msg.msg.push("0好！");
      }
   }
   else if(mapkey == "p_1_6_2")
   {
      if(_root.triggerEvent("mapevent",7))
      {
         showdialog = true;
         msg.msg.push("0真不妙...已经到处都是魔物了...");
         msg.msg.push("1我很担心父皇呢...不知道他怎么了...");
         msg.msg.push("0不用担心...我答应你一定会将国皇救出！");
         msg.msg.push("1谢谢你...我们继续寻找吧。不过要小心魔物...它们好像都很凶恶。");
         msg.msg.push("0明白了。");
      }
   }
   else if(mapkey == "p_1_10_3")
   {
      if(_root.triggerEvent("mapevent",8))
      {
         showdialog = true;
         msg.id[2] = "i47";
         msg.name[2] = "亡灵之火";
         msg.msg.push("1看...这大概是皇宫内守卫的亡灵吧...真可怜...对不起你们...");
         msg.msg.push("0可恶的魔物，竟然还到处杀人...！我一定要把它们...");
         msg.msg.push("1等等！我的头饰对这些亡灵有点反应，我能听到他们的声音！");
         msg.msg.push("2公主陛下...战士...很抱歉我们实力并不足以保护这里...现在我们都这个样子了...");
         msg.msg.push("2可是我还想战斗...公主陛下，请你允许我们经由陛下你的头饰将力量传达给这位战士...");
         msg.msg.push("2我们能够藉此回复战士的一颗气息...希望这样能帮助到你们...");
         msg.msg.push("1好...太好了，有你们的帮忙，我们的冒险必定会更加顺利。");
      }
   }
   else if(mapkey == "p_15_6_10")
   {
      if(_root.triggerEvent("mapevent",10))
      {
         showdialog = true;
         msg.msg.push("0终于到了最终决战了...你放心，我必定会把国王安然地救出来！");
         msg.msg.push("1我相信你...谢谢");
         msg.msg.push("0在战斗中要小心了！");
         msg.msg.push("1好");
      }
   }
   else if(mapkey == "p_15_6_5")
   {
      if(_root.triggerEvent("mapevent",11))
      {
         showdialog = true;
         msg.id[2] = "m85";
         msg.name[2] = "魔界之王-古顿";
         msg.msg.push("0魔王！你的死期到了！");
         msg.msg.push("2勇士...我等了你很久！我就知道你一定能打到来这里！");
         msg.msg.push("2不过一切都太迟了，我储存的能量已经到达顶点，这里很快就会变成寂静一片的荒野！");
         msg.msg.push("0我不会让你这样做的！你先问过我的剑吧！");
         msg.msg.push("2哈哈！不撼一击的人类，我看你们只有嘴上功夫强！来吧！快点打败我！如果你能够的话！哈哈哈");
         msg.msg.push("0我来了！公主你要小心了！");
         msg.msg.push("1好的，我不会扯你后腿！");
      }
   }
   else if(mapkey == "x_23_6_2")
   {
      _root.machar.myhp = _root.enterBonusHP;
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
