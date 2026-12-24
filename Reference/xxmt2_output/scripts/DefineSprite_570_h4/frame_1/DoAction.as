talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "r_23_3_5")
   {
      msg.name[2] = "妖精";
      if(_root.triggerEvent("manevent",8))
      {
         _root.enableEvent("itemlist",3);
         msg.msg.push("2噢！你居然把这东西一口给喝掉这么浪费！");
         msg.msg.push("0啊...这个不用来喝还可以做什么？");
         msg.msg.push("2喝是一定了。但你有道具袋的话就可以把它们储存起来，在往后的时间才喝呀！");
         msg.msg.push("2而且还可给公主使用哩。");
         msg.msg.push("0但我没有什么道具袋呢...");
         msg.msg.push("2看在我们这么有缘，给你这个道具袋吧～");
         msg.msg.push("2按 b 就能查看袋中的道具了。");
         msg.msg.push("8getAchievement-nachieve-15");
         msg.msg.push("9按 b 能查看冒险袋。");
      }
      else
      {
         msg.msg.push("2按 b 就能查看袋中的道具了。");
         msg.msg.push("2自己不要喝，家人也要喝！公主没体力时就要给她喝啊。");
      }
   }
   else if(mapkey == "r_21_3_4")
   {
      msg.name[2] = "妖精";
      msg.msg.push("2你看到吗？在我身后的是邪眼史莱姆。\n它们是魔界特有的凶恶种史莱姆。");
      msg.msg.push("2它们的邪眼能力会使你在这层不能使用黄金之羽根飞行。\n所以最好把它们处理掉。");
   }
   else if(mapkey == "r_19_7_2")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2公主所配带的饰物有抗魔效能，可抵抗魔法攻击的伤害啊～");
      msg.msg.push("1难怪被魔法击中时好像不怎有感觉...");
   }
   else if(mapkey == "r_17_11_7")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2这塔有很多密室的...不知道你有没有找到没有？嘻嘻");
      msg.msg.push("2还有有时候不要被事物的外表骗了呢～");
      msg.msg.push("0？？？有点听不懂...");
   }
   else if(mapkey == "s_8_8_2")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2小心落穴～一去不复返喔～");
   }
   else if(mapkey == "r_13_1_8")
   {
      msg.name[2] = "小妖精";
      if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
      {
         msg.msg.push("2噢！是三相之力呢～想你必定做好准备对抗白银系史莱姆吧！");
         msg.msg.push("2告诉你黄金史莱姆的战斗方法，");
         msg.msg.push("2在战斗中你会看到左中右分别有三组正方框，当其中一组的两个框重迭时，");
         msg.msg.push("2你按相应的按键就能给予它伤害了，相反就会受到伤害啊～");
         msg.msg.push("2按数字1 是左面的一组，数字2 是中间的一组，数字3 是右面的一组！都记住了吗？");
      }
      else
      {
         msg.msg.push("2如过你有三相之力，我有个很有用的秘密说给你啊～");
      }
   }
   else if(mapkey == "r_12_11_5")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2防御术中「精灵罩」的防御提升效果是会变动的，建议在战斗前先按 h 查看一下目前的效果。");
   }
   else if(mapkey == "r_11_11_8")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2我看你好像很久没使用过随意门了～");
      msg.msg.push("0的确是没什么机会用得上...");
      msg.msg.push("2呵呵呵...不过提一提你啊～以后需要用很多随意门的呀！");
      msg.msg.push("2记得随时准备一定数量的呢～回头路可不好走啊！哈哈");
   }
   else if(mapkey == "r_9_8_10")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2不要在这儿迷路啊～");
   }
   else if(mapkey == "r_3_5_3")
   {
      msg.name[2] = "妖精";
      if(_root.triggerEvent("manevent",13))
      {
         msg.msg.push("2啊！是你们！你们怎么会在这里！？");
         msg.msg.push("0是上次帮助过我们的妖精！");
         msg.msg.push("2想不到还有机会见面呢。可是你们知道这里是哪里吗？踏入了这座魔塔啊，那证明了你们已闯入魔界了！");
         msg.msg.push("0这里是魔界！？其实我们是在找出口才会进来这里的！");
         msg.msg.push("2那就奇怪了...这里只有走往魔界的出口。难道你们被施了幻术吗？");
         msg.msg.push("2你们还是继续走吧...说不定会找到解决办法的！");
         msg.msg.push("0好的！我们快将找到真相了！");
         msg.msg.push("2往后说不定还会有更凶恶的魔物，你们要小心点啊！");
         msg.msg.push("0这个当然！我们要活着离开魔塔呢！");
         msg.msg.push("1谢谢你。");
      }
      else
      {
         msg.msg.push("2魔物可能会袭击公主的，你要好好保护她啊！");
      }
   }
   else if(mapkey == "r_7_5_5")
   {
      msg.name[2] = "小妖精";
      msg.msg.push("2在这塔某处有着一瓶充满神圣力量的圣水，喝的时间体力越高效果越好啊！");
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
